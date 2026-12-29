# Lightweight Deployer

Watches GHCR images and redeploys their Portainer stacks when a new `latest` is published. It only calls Portainer webhooks: no Docker socket, nothing exposed.

## Usage

```yaml
services:
  deployer:
    image: ghcr.io/<your-github-username>/deployer:latest
    container_name: deployer
    restart: unless-stopped
    environment:
      WATCH: |
        <owner>/<image>=${IMAGE_WEBHOOK}
        <owner>/<another-image>=${ANOTHER_IMAGE_WEBHOOK}
    volumes:
      - deployer_state:/state

volumes:
  deployer_state:
```

Set each `*_WEBHOOK` variable to that stack's Portainer webhook URL, e.g. under **Environment variables** when deploying the stack in Portainer.

| Variable   | Required | Description |
|------------|----------|-------------|
| `WATCH`    | Yes | One `owner/image=webhook-url` per line. Image names in lowercase |
| `INTERVAL` | No  | Seconds between checks (default `300`) |

### Notes

- Images must be public on GHCR.
- On first run it records the current image without deploying, so make sure each
  stack is up to date before adding it.
- Webhook URLs must use a valid certificate (e.g. via Nginx Proxy Manager), not
  Portainer's self-signed one.
- List each image once.

---
> [!TIP] 
>
> For a GitHub user `octocat` and domain `example.com`:
>
> Stack in Portainer:
>```yaml
>services:
>  deployer:
>    image: ghcr.io/octocat/deployer:latest
>    container_name: deployer
>    restart: unless-stopped
>    environment:
>      WATCH: |
>        octocat/ddns=${DDNS_WEBHOOK}
>    volumes:
>      - deployer_state:/state
>
>volumes:
>  deployer_state:
>```
> Then we set the portainer environment variable on the stack page:
> | Name   | Value |
> |------------|----------|
> | `DDNS_WEBHOOK`    | https://portainer.example.com/api/stacks/webhooks/3f2a9c1e-7b4d-4e8a-9f61-2c5d8e0b7a43 |
>
>

## Development

`main` is protected: changes go through a pull request. Builds use the shared `docker-publish` workflow. Pull requests build the image as a check, and merging to `main` publishes it to GHCR.