package scheme

// This package bulk-registers Kubernetes API groups into legacyscheme.Scheme
// so that gitops-engine's diff normalizer can run scheme.ConvertToVersion on
// any user-shipped manifest type.
//
// Registration is intentionally scoped to API groups whose types can appear
// in GitOps manifests (workloads, networking, RBAC, storage, etc.). Runtime-
// only API groups whose types never appear in manifests are deliberately NOT
// registered, both to keep the dependency surface tight and to avoid
// transitively pulling kube-apiserver code paths that govulncheck flags for
// server-side CVEs irrelevant to a client library:
//
//   - admission/install       (AdmissionReview — runtime webhook payloads)
//   - authentication/install  (TokenReview — runtime auth requests)
//   - authorization/install   (SubjectAccessReview — runtime auth requests)
//   - imagepolicy/install     (ImageReview — runtime image policy webhook)
//
// admissionregistration/install (ValidatingWebhookConfiguration,
// MutatingWebhookConfiguration) is kept because those resources DO appear in
// GitOps manifests as part of operator/webhook installations.

import (
	"k8s.io/kubernetes/pkg/api/legacyscheme"

	_ "k8s.io/kubernetes/pkg/apis/admissionregistration/install"
	_ "k8s.io/kubernetes/pkg/apis/apps/install"
	_ "k8s.io/kubernetes/pkg/apis/autoscaling/install"
	_ "k8s.io/kubernetes/pkg/apis/batch/install"
	_ "k8s.io/kubernetes/pkg/apis/certificates/install"
	_ "k8s.io/kubernetes/pkg/apis/coordination/install"
	_ "k8s.io/kubernetes/pkg/apis/core/install"
	_ "k8s.io/kubernetes/pkg/apis/discovery/install"
	_ "k8s.io/kubernetes/pkg/apis/events/install"
	_ "k8s.io/kubernetes/pkg/apis/extensions/install"
	_ "k8s.io/kubernetes/pkg/apis/flowcontrol/install"
	_ "k8s.io/kubernetes/pkg/apis/networking/install"
	_ "k8s.io/kubernetes/pkg/apis/node/install"
	_ "k8s.io/kubernetes/pkg/apis/policy/install"
	_ "k8s.io/kubernetes/pkg/apis/rbac/install"
	_ "k8s.io/kubernetes/pkg/apis/scheduling/install"
	_ "k8s.io/kubernetes/pkg/apis/storage/install"
)

var Scheme = legacyscheme.Scheme
