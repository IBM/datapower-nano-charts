# Valkey Standalone

Minimal Valkey standalone setup for Kubernetes. This operator manages Valkey standalone deployments.

## Pre-Requisites

- Helm v3+
- Kubernetes v1.33+
- Valkey Operator (must be installed in the cluster)
- IBM Entitlement Key (for pulling images from `cp.icr.io`)

## Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| valkeyStandalone.name | string | `"valkey"` | Name of the Valkey instance |
| valkeyStandalone.image | string | `"cp.icr.io/cp/datapower/valkey"` | Valkey container image |
| valkeyStandalone.tag | string | `"8.1.12"` | Valkey image tag |
| valkeyStandalone.imagePullPolicy | string | `"Always"` | Image pull policy |
| valkeyStandalone.imagePullSecrets | list | `[{"name": "ibm-entitlement-key"}]` | Image pull secrets |
| valkeyStandalone.valkeySecret.secretName | string | `""` | Secret containing Valkey password (empty = auth disabled) |
| valkeyStandalone.valkeySecret.secretKey | string | `""` | Key in secret containing password |
| valkeyStandalone.resources | object | `{}` | Resource requests/limits |
| valkeyStandalone.livenessProbe | object | See values.yaml | Liveness probe configuration |
| valkeyStandalone.readinessProbe | object | See values.yaml | Readiness probe configuration |
| TLS.ca | string | `"ca.crt"` | CA certificate key name |
| TLS.cert | string | `"tls.crt"` | TLS certificate key name |
| TLS.key | string | `"tls.key"` | TLS private key name |
| TLS.secret.secretName | string | `""` | Secret containing TLS certificates (TLS is enabled only when all four TLS fields are set) |
| externalConfig.enabled | bool | `false` | Enable additional Valkey configuration via ConfigMap |
| externalConfig.data | string | See values.yaml | Additional Valkey configuration directives |
| storage.enabled | bool | `false` | Enable persistent storage |
| storage.volumeClaimTemplate | object | `nil` | PVC template for storage |
| persistentVolumeClaimRetentionPolicy.whenDeleted | string | `"Delete"` | PVC retention when deleted |
| persistentVolumeClaimRetentionPolicy.whenScaled | string | `"Retain"` | PVC retention when scaled |
| externalService.enabled | bool | `false` | Create an additional LoadBalancer/NodePort Service for the pod |
| externalService.annotations | object | `nil` | Annotations for the additional Service |
| externalService.serviceType | string | `"LoadBalancer"` | Additional Service type |
| externalService.port | int | `6379` | Additional Service port |
| externalService.nodePort | int | `nil` | NodePort (only used when `serviceType` is `NodePort`) |

## Installation

### Create image pull secret

Valkey images reside in IBM Entitled Registry (`cp.icr.io`), which requires authentication. If you are installing from this registry, you will need to create a Secret with credentials to authenticate. If you are using a private registry, consult your cluster admins to understand how to configure an image pull secret for your environment. The below example assumes `cp.icr.io` is being used.

Create a Secret with your IBM Entitlement Key in the namespace you just created.

In the below example, `ibm-entitlement-key` is the name of the Secret. If you use a different name, be sure to update `imagePullSecrets` in `values.yaml` accordingly.

```
kubectl create -n $namespace secret \
    docker-registry \
    ibm-entitlement-key \
    --docker-username=cp \
    --docker-password=<entitlement-key> \
    --docker-server=cp.icr.io
```

### Create Valkey password secret

Create a Secret containing the password for Valkey authentication.

In the below example, `valkey-secret` is the name of the Secret. If you use a different name, be sure to update `valkeyStandalone.valkeySecret.secretName` in `values.yaml` accordingly.

```
kubectl create -n $namespace secret generic valkey-secret \
    --from-literal=password=<your-password>
```

### Create TLS secret

TLS is enabled when all four TLS values (`TLS.ca`, `TLS.cert`, `TLS.key`, `TLS.secret.secretName`) are non-empty. The Valkey operator then expects a Kubernetes Secret containing the CA certificate, TLS certificate, and TLS private key. The `TLS.ca`, `TLS.cert`, and `TLS.key` values specify the **key names** (filenames) within that Secret, and `TLS.secret.secretName` specifies the Secret itself.

Create the Secret using your certificate files:

```bash
kubectl create -n $namespace secret generic valkey-tls-certs \
    --from-file=ca.crt=<path-to-ca-cert> \
    --from-file=tls.crt=<path-to-tls-cert> \
    --from-file=tls.key=<path-to-tls-key>
```

The key names (`ca.crt`, `tls.crt`, `tls.key`) must match the values set for `TLS.ca`, `TLS.cert`, and `TLS.key` in `values.yaml`. If you use different filenames or an existing Secret, update those values accordingly.

If TLS is not required, leave `TLS.secret.secretName` empty in `values.yaml` and skip this step.

> **Note:** Mutual TLS (mTLS) is enabled by default — the operator sets `tls-auth-clients yes`, which requires clients to present a valid certificate. To disable mutual auth or supply other additional Valkey configuration, enable `externalConfig` in `values.yaml` and provide the desired directives:
>
> ```yaml
> externalConfig:
>   enabled: true
>   data: |
>     tls-auth-clients no
> ```

### Install the chart

Prior to installing the chart, adjust `values.yaml` as desired. When you're ready, install the chart in the namespace you created above.

```bash
helm install -n $namespace valkey .
```

`valkey` is the Helm release name, you can customize this if you wish. This name will be used in subsequent operations like upgrading or uninstalling.

`.` implies that the `helm install` command is being run in the same directory as this README. If you are running from a different directory, adjust the path accordingly.

## External Configuration

Additional Valkey configuration directives can be supplied via a ConfigMap by enabling `externalConfig`. When enabled, the chart creates a ConfigMap containing the provided directives and the operator mounts it into the Valkey instance.

To use it, set `externalConfig.enabled: true` and provide your directives under `externalConfig.data` in `values.yaml`:

```yaml
externalConfig:
  enabled: true
  data: |
    tcp-keepalive 400
    slowlog-max-len 158
    stream-node-max-bytes 2048
```

This is also the mechanism used to override TLS mutual authentication. For example, to disable client certificate requirements:

```yaml
externalConfig:
  enabled: true
  data: |
    tls-auth-clients no
```

## Example with Storage

```yaml
storage:
  enabled: true
  volumeClaimTemplate:
    spec:
      accessModes:
        - ReadWriteOnce
      resources:
        requests:
          storage: 1Gi
      storageClassName: standard
```

## Upgrading

You can use `helm upgrade` to upgrade to a new chart version, or to modify an existing release using `values.yaml`. To upgrade an existing Helm release of Valkey standalone, confirm the namespace and name of the release using `helm list`:

```
helm list -n $namespace
```

The following example will use release name `valkey`. The `helm upgrade` is equivalent to `helm install` that was done above (same arguments):

```
helm upgrade -n $namespace valkey .
```

## Uninstalling

To uninstall the Valkey standalone release:

```bash
helm uninstall -n $namespace valkey
```
