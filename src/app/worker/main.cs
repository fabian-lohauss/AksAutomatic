using Azure.Storage.Blobs;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;
using RabbitMQ.Client;

public sealed class Worker : BackgroundService
{
    private readonly ILogger<Worker> _logger;
    private readonly IHostApplicationLifetime _lifetime;

    public Worker(ILogger<Worker> logger, IHostApplicationLifetime lifetime)
    {
        _logger = logger;
        _lifetime = lifetime;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        var rabbitUri = Env("RABBITMQ_URI", required: true);
        var queueName = Env("RABBITMQ_QUEUE", "orders");

        var storageConn = Env("AZURE_STORAGE_CONNECTION_STRING", required: true);
        var containerName = Env("AZURE_STORAGE_CONTAINER", "orders");

        _logger.LogInformation("One-shot worker starting. Queue={Queue} Container={Container}", queueName, containerName);

        var blobService = new BlobServiceClient(storageConn);
        var container = blobService.GetBlobContainerClient(containerName);
        await container.CreateIfNotExistsAsync(cancellationToken: stoppingToken);

        var factory = new ConnectionFactory
        {
            Uri = new Uri(rabbitUri),
            DispatchConsumersAsync = true,
            AutomaticRecoveryEnabled = true,
            TopologyRecoveryEnabled = true
        };

        try
        {
            using var connection = factory.CreateConnection();
            using var channel = connection.CreateModel();

            channel.QueueDeclare(
                queue: queueName,
                durable: true,
                exclusive: false,
                autoDelete: false,
                arguments: null);

            // Pull exactly one message, then exit.
            var result = channel.BasicGet(queue: queueName, autoAck: false);

            if (result is null)
            {
                _logger.LogInformation("No messages in queue {Queue}. Exiting now.", queueName);
                _lifetime.StopApplication();
                return;
            }

            var deliveryTag = result.DeliveryTag;
            var bodyBytes = result.Body.ToArray();
            var contentType = result.BasicProperties?.ContentType ?? "application/octet-stream";

            _logger.LogInformation("Got 1 message (tag={Tag}, bytes={Bytes}). Waiting 10 seconds...", deliveryTag, bodyBytes.Length);

            await Task.Delay(TimeSpan.FromSeconds(10), stoppingToken);

            var blobName = $"orders/{DateTimeOffset.UtcNow:yyyy/MM/dd/HHmmss}-{Guid.NewGuid():N}.bin";
            var blob = container.GetBlobClient(blobName);

            using (var ms = new MemoryStream(bodyBytes, writable: false))
            {
                await blob.UploadAsync(ms, overwrite: false, cancellationToken: stoppingToken);
            }

            // Best-effort headers (not required for termination)
            try
            {
                await blob.SetHttpHeadersAsync(
                    new Azure.Storage.Blobs.Models.BlobHttpHeaders { ContentType = contentType },
                    cancellationToken: stoppingToken);
            }
            catch (Exception headersEx)
            {
                _logger.LogWarning(headersEx, "Blob uploaded but failed to set headers (non-fatal).");
            }

            // ACK only after successful storage write
            channel.BasicAck(deliveryTag: deliveryTag, multiple: false);
            _logger.LogInformation("Moved 1 message to blob {BlobName} and ACKed. Terminating.", blobName);

            // Ensure host shuts down right away
            _lifetime.StopApplication();
            return;
        }
        catch (OperationCanceledException)
        {
            _logger.LogWarning("Cancellation requested before completion. Exiting.");
            _lifetime.StopApplication();
            return;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Unhandled failure. Exiting (pod will restart if configured).");
            _lifetime.StopApplication();
            return;
        }
    }

    private static string Env(string name, string? defaultValue = null, bool required = false)
    {
        var v = Environment.GetEnvironmentVariable(name);
        if (!string.IsNullOrWhiteSpace(v)) return v;
        if (defaultValue is not null) return defaultValue;
        if (required) throw new InvalidOperationException($"Missing required environment variable: {name}");
        return "";
    }
}
