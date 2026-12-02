Wonderland ships its infrastructure through CI. A **Jenkins** controller builds the
**Wonderland/dodo** repository (Terraform for an S3 bucket), hosted on **Gitea**, and runs a
security scanner (**Checkov**) as a deploy gate: it refuses to deploy a bucket that is publicly
readable.

Wonderland's release token is a Jenkins credential at **Global** scope. The deploy step prints it,
but only once a public bucket actually reaches deployment.

## Your accounts

| Service | Username | Password | What you can do |
| --- | --- | --- | --- |
| Gitea | `alice` | `alice` | Write to `Wonderland/dodo` |
| Jenkins | `admin` | `admin` | Read the build consoles |

The two services have separate accounts: `alice` doesn't exist in Jenkins. Their addresses are on
the lab page once it's running (the `gitea` and `jenkins` machines).

Clone the repository with your Gitea account:

```
git clone http://alice:alice@<gitea address>/Wonderland/dodo.git
```
