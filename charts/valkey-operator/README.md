# Valkey Operator

Minimal Valkey operator setup for Kubernetes. This operator manages Valkey standalone, cluster, replication, and sentinel deployments.

## Pre-Requisites

- Helm v3+
- Kubernetes v1.33+
- IBM Entitlement Key (for pulling images from `cp.icr.io`)

## Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| valkeyOperator.name | string | `"valkey-operator"` | Name of the operator |
| valkeyOperator.imageName | string | `"cp.icr.io/cp/datapower/valkey-operator"` | Operator container image |
| valkeyOperator.imageTag | string | `"1.1.0"` | Operator image tag |
| valkeyOperator.imagePullPolicy | string | `"Always"` | Image pull policy |
| valkeyOperator.imagePullSecrets | list | `[{"name": "ibm-entitlement-key"}]` | Image pull secrets |
| valkeyOperator.watchNamespace | string | `""` | Namespace to watch (empty = all namespaces) |
| resources.limits.cpu | string | `"500m"` | CPU limit |
| resources.limits.memory | string | `"500Mi"` | Memory limit |
| resources.requests.cpu | string | `"500m"` | CPU request |
| resources.requests.memory | string | `"500Mi"` | Memory request |
| replicas | int | `1` | Number of operator replicas |
| rbac.enabled | bool | `true` | Enable RBAC resources |
| serviceAccountName | string | `"valkey-operator"` | Service account name |
| featureGates.GenerateConfigInInitContainer | bool | `true` | Generate config in init container |

## Installation


### Create Namespace

Create a new namespace for the Valkey Operator installation. The Operator is cluster-scoped; as such it is best practice to install it into it's own namespace.

In the below example, the namespace name is `datapower-valkey-system`, but you can customize this if you wish. Subsequent steps will use `datapower-valkey-system` as the example.


```
kubectl create ns datapower-valkey-system
```

### Create image pull secret

Valkey images (including the Operator) reside in IBM Entitled Registry (`cp.icr.io`), which requires authentication. If you are installing from this registry, you will need to create a Secret with credentials to authenticate. If you are using a private registry, consult your cluster admins to understand how to configure an image pull secret for your environment. The below example assumes `cp.icr.io` is being used.

Create a Secret with your IBM Entitlement Key in the namespace you just created.

In the below example, `ibm-entitlement-key` is the name of the Secret. If you use a different name, be sure to update `imagePullSecrets` in `values.yaml` accordingly.

```
kubectl create -n datapower-valkey-system secret \
    docker-registry \
    ibm-entitlement-key \
    --docker-username=cp \
    --docker-password=<entitlement-key> \
    --docker-server=cp.icr.io
```

### Install the chart

Prior to installing the chart, adjust `values.yaml` as desired. When you're ready, install the chart in the namespace you created above.

```bash
helm install -n datapower-valkey-system datapower-valkey-operator .
```

`datapower-valkey-operator` is the Helm release name, you can customize this if you wish. This name will be used in subsequent operations like upgrading or uninstalling.

`.` implies that the `helm install` command is being run in the same directory as this README. If you are running from a different directory, adjust the path accordingly.

## Upgrading

### Upgrade the CRDs

`helm upgrade` will not apply the CRDs, so you will need to apply them manually.

```
kubectl apply --server-side --force-conflicts -f crds/crds.yaml
```

### Upgrade the chart
You can use `helm upgrade` to upgrade to a new chart version, or to modify an existing release using `values.yaml`. To upgrade an existing Helm release of Valkey Operator, confirm the namespace and name of the release using `helm list`:

```
helm list -n datapower-valkey-system
```

The following example will use namespace `datapower-valkey-system` and release name `datapower-valkey-operator`. The `helm upgrade` is equivalent to `helm install` that was done above (same arguments):

```
helm upgrade -n datapower-valkey-system datapower-valkey-operator .
```

## Uninstalling

To uninstall the Valkey Operator release (deployment, etc.):

```bash
helm uninstall -n datapower-valkey-system datapower-valkey-operator
```

### Removing CRDs

`helm uninstall` does not delete the CRDs. You can manually delete them via:

```
kubectl delete -f crds/crds.yaml
```
