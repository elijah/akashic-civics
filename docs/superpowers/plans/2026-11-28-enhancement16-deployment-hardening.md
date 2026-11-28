# Enhancement 16: Deployment Hardening & Advanced Monitoring / API Gateway

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Productionize Akashic Civics on Kubernetes via a modernized modular umbrella Helm chart with full observability (Prometheus/Loki/Jaeger/Grafana/Alertmanager), an API gateway (Kong with rate limiting, JWT/OAuth2/OIDC auth, API versioning, schema validation), and security hardening for ISO 27001 / SOC 2 compliance.

**Architecture:** Modular umbrella Helm chart (`helm/akashic-civics/`) with sub-charts for app services (dashboard, R bridge, statistical, reporting), observability stack, API gateway, and security hardening. Each sub-chart independently installable, wired via shared `values.yaml`.

**Tech Stack:** Kubernetes, Helm, Docker, Kong (API gateway), Prometheus, Loki, Grafana, Jaeger, Alertmanager, cert-manager, Sealed Secrets, Node.js (`prom-client`, `winston`), OpenTelemetry.

---
## Task 1: Scaffold the umbrella Helm chart

**Files:**
- Create: `helm/akashic-civics/Chart.yaml`
- Create: `helm/akashic-civics/values.yaml`
- Create: `helm/akashic-civics/values.production.yaml`
- Create: `helm/akashic-civics/values.staging.yaml`
- Create: `helm/akashic-civics/.helmignore`

- [ ] **Step 1: Write Chart.yaml for the umbrella chart**

```yaml
apiVersion: v2
name: akashic-civics
description: Umbrella chart for Akashic Civics deployment with observability and API gateway
type: application
version: 0.1.0
appVersion: "1.17.0"
dependencies:
  - name: app
    version: 0.1.0
    repository: "file://charts/app"
    condition: app.enabled
  - name: r-interface
    version: 0.1.0
    repository: "file://charts/r-interface"
    condition: rInterface.enabled
  - name: statistical
    version: 0.1.0
    repository: "file://charts/statistical"
    condition: statistical.enabled
  - name: reporting
    version: 0.1.0
    repository: "file://charts/reporting"
    condition: reporting.enabled
  - name: observability
    version: 0.1.0
    repository: "file://charts/observability"
    condition: observability.enabled
  - name: api-gateway
    version: 0.1.0
    repository: "file://charts/api-gateway"
    condition: apiGateway.enabled
  - name: security
    version: 0.1.0
    repository: "file://charts/security"
    condition: security.enabled
```

- [ ] **Step 2: Write umbrella values.yaml with feature flags**

```yaml
global:
  imagePullSecrets: []
  namespace: akashic-civics
  domain: akashic-civics.example.com

app:
  enabled: true
  replicaCount: 2
  image:
    repository: ghcr.io/akashic/civics-dashboard
    tag: "1.17.0"
  service:
    type: ClusterIP
    port: 8080
  metricsPort: 9090

rInterface:
  enabled: true
  replicaCount: 2
  image:
    repository: ghcr.io/akashic/civics-r-bridge
    tag: "1.17.0"
  service:
    type: ClusterIP
    port: 8080

statistical:
  enabled: true
  replicaCount: 2
  image:
    repository: ghcr.io/akashic/civics-statistical
    tag: "1.17.0"

reporting:
  enabled: true
  replicaCount: 1
  image:
    repository: ghcr.io/akashic/civics-reporting
    tag: "1.17.0"

observability:
  enabled: true
  prometheus:
    enabled: true
    retention: 30d
  loki:
    enabled: true
  grafana:
    enabled: true
    adminPassword: ""  # set via sealed secret
  jaeger:
    enabled: true
  alertmanager:
    enabled: true

apiGateway:
  enabled: true
  image:
    repository: kong
    tag: "3.6"
  jwt:
    issuer: https://auth.akashic-civics.example.com
  rateLimit:
    defaultLimit: 100
    defaultPeriod: 60

security:
  enabled: true
  mtls:
    enabled: true
  sealedSecrets:
    enabled: true
  audit:
    enabled: true
    storageClass: immutable

## Task 2: App sub-chart — dashboard service

**Files:**
- Create: `helm/akashic-civics/charts/app/Chart.yaml`
- Create: `helm/akashic-civics/charts/app/values.yaml`
- Create: `helm/akashic-civics/charts/app/templates/deployment.yaml`
- Create: `helm/akashic-civics/charts/app/templates/service.yaml`
- Create: `helm/akashic-civics/charts/app/templates/pod-disruption-budget.yaml`
- Create: `helm/akashic-civics/charts/app/templates/networkpolicy.yaml`

- [ ] **Step 1: Write app Chart.yaml**

```yaml
apiVersion: v2
name: app
description: Akashic Civics dashboard service (Express REST API)
type: application
version: 0.1.0
appVersion: "1.17.0"
```

- [ ] **Step 2: Write app values.yaml**

```yaml
replicaCount: 2
image:
  repository: ghcr.io/akashic/civics-dashboard
  tag: "1.17.0"
service:
  type: ClusterIP
  port: 8080
metricsPort: 9090
resources:
  limits:
    cpu: 500m
    memory: 512Mi
  requests:
    cpu: 100m
    memory: 128Mi
```

- [ ] **Step 3: Write app deployment.yaml**

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ include "akashic-civics.app.fullname" . }}
  labels:
    {{- include "akashic-civics.app.labels" . | nindent 4 }}
spec:
  replicas: {{ .Values.replicaCount }}
  selector:
    matchLabels:
      {{- include "akashic-civics.app.selectorLabels" . | nindent 6 }}
  template:
    metadata:
      labels:
        {{- include "akashic-civics.app.selectorLabels" . | nindent 8 }}
    spec:
      containers:
        - name: dashboard
          image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
          ports:
            - containerPort: 8080
            - containerPort: 9090
              name: metrics
          livenessProbe:
            httpGet:
              path: /healthz
              port: 8080
            initialDelaySeconds: 10
            periodSeconds: 15
          readinessProbe:
            httpGet:
              path: /readyz
              port: 8080
            initialDelaySeconds: 5
            periodSeconds: 10
          startupProbe:
            httpGet:
              path: /readyz
              port: 8080
            initialDelaySeconds: 3
            periodSeconds: 5
            failureThreshold: 30
          resources:
            {{- toYaml .Values.resources | nindent 12 }}
```

- [ ] **Step 4: Write app service.yaml**

```yaml
apiVersion: v1
kind: Service
metadata:
  name: {{ include "akashic-civics.app.fullname" . }}
  labels:
    {{- include "akashic-civics.app.labels" . | nindent 4 }}
spec:
  type: {{ .Values.service.type }}
  ports:
    - port: 8080
      targetPort: 8080
      protocol: TCP
      name: http
    - port: 9090
      targetPort: 9090
      protocol: TCP
      name: metrics
  selector:
    {{- include "akashic-civics.app.selectorLabels" . | nindent 4 }}
```

- [ ] **Step 5: Write app pod-disruption-budget.yaml**

```yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: {{ include "akashic-civics.app.fullname" . }}
spec:
  minAvailable: 1
  selector:
    matchLabels:
      {{- include "akashic-civics.app.selectorLabels" . | nindent 6 }}
```

- [ ] **Step 6: Write app networkpolicy.yaml**

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: {{ include "akashic-civics.app.fullname" . }}-ingress
spec:
  podSelector:
    matchLabels:
      {{- include "akashic-civics.app.selectorLabels" . | nindent 6 }}
  policyTypes:
    - Ingress
    - Egress
  ingress:
    - from:
        - namespaceSelector: {}
          podSelector:
            matchLabels:
              app.kubernetes.io/name: api-gateway
      ports:
        - port: 8080
          protocol: TCP
        - port: 9090
          protocol: TCP
  egress:
    - to:
        - namespaceSelector: {}
      ports:
        - port: 53
          protocol: UDP
        - port: 53
          protocol: TCP

- [ ] **Step 7: Write r-interface networkpolicy.yaml**
- [ ] **Step 8: Write r-interface audit policy config (WORM storage path)**

---
## Task 3: Statistical sub-chart

**Files:**
- Create: `helm/akashic-civics/charts/statistical/Chart.yaml`
- Create: `helm/akashic-civics/charts/statistical/values.yaml`
- Create: `helm/akashic-civics/charts/statistical/templates/deployment.yaml`

- [ ] **Step 1: Write statistical Chart.yaml**

```yaml
apiVersion: v2
name: statistical
description: Statistical analysis modules (logistic, survival, causal inference)
type: application
version: 0.1.0
appVersion: "1.17.0"
```

- [ ] **Step 2: Write statistical values.yaml**

```yaml
replicaCount: 2
image:
  repository: ghcr.io/akashic/civics-statistical
  tag: "1.17.0"
analysisPackages:
  - logistic_regression
  - survival_analysis
  - causal_inference
  - bayesian_analysis
```

- [ ] **Step 3: Write statistical deployment.yaml**

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ include "akashic-civics.statistical.fullname" . }}
spec:
  replicas: {{ .Values.replicaCount }}
  selector:
    matchLabels:
      {{- include "akashic-civics.statistical.selectorLabels" . | nindent 6 }}
  template:
    metadata:
      labels:
        {{- include "akashic-civics.statistical.selectorLabels" . | nindent 8 }}
    spec:
      containers:
        - name: analyzer
          image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
          command: ["node", "src/statistical/logistic_regression.ts"]
          envFrom:
            - secretRef:
                name: akashic-civics-secrets
          resources:
            limits:
              cpu: 500m
              memory: 512Mi
```

- [ ] **Step 4: Write statistical service.yaml**

```yaml
apiVersion: v1
kind: Service
metadata:
  name: {{ include "akashic-civics.statistical.fullname" . }}
  labels:
    {{- include "akashic-civics.statistical.labels" . | nindent 4 }}
spec:
  type: ClusterIP
  ports:
    - port: 9090
      targetPort: 9090
      protocol: TCP
      name: metrics
```

---
## Task 4: Observability sub-chart

**Files:**
- Create: `helm/akashic-civics/charts/observability/Chart.yaml`
- Create: `helm/akashic-civics/charts/observability/values.yaml`
- Create: `helm/akashic-civics/charts/observability/templates/prometheus-deployment.yaml`
- Create: `helm/akashic-civics/charts/observability/templates/configmap-prometheus.yaml`
- Create: `helm/akashic-civics/charts/observability/templates/loki-deployment.yaml`
- Create: `helm/akashic-civics/charts/observability/templates/grafana-deployment.yaml`
- Create: `helm/akashic-civics/charts/observability/templates/jaeger-deployment.yaml`
- Create: `helm/akashic-civics/charts/observability/templates/alertmanager-deployment.yaml`

- [ ] **Step 1: Write observability Chart.yaml**

```yaml
apiVersion: v2
name: observability
description: Prometheus, Loki, Grafana, Jaeger, Alertmanager stack
type: application
version: 0.1.0
appVersion: "1.17.0"
```

- [ ] **Step 2: Write observability values.yaml**

```yaml
prometheus:
  enabled: true
  retention: 30d
loki:
  enabled: true
grafana:
  enabled: true
  adminPassword: ""
jaeger:
  enabled: true
alertmanager:
  enabled: true
```

- [ ] **Step 3: Write prometheus deployment.yaml**

```yaml
apiVersion: monitoring.k8s.io/v1
kind: Deployment
metadata:
  name: {{ include "akashic-civics.observability.prometheus.fullname" . }}
spec:
  replicas: {{ .Values.prometheus.enabled | default true }}
  selector:
    matchLabels:
      app.kubernetes.io/component: prometheus
  template:
    metadata:
      labels:
        component: prometheus
    spec:
      containers:
        - name: prometheus
          image: prom/prometheus:latest
          args: ["--scan-interval=15s"]
          ports:
            - containerPort: 9090
          volumeMounts:
            - name: prometheus-config
              mountPath: /etc/prometheus/
      volumes:
        - name: prometheus-config
          configMap:
            name: {{ include "akashic-civics.observability.prometheus.configmap.fullname" . }}
```

- [ ] **Step 4: Write prometheus configmap-prometheus.yaml**

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: {{ include "akashic-civics.observability.prometheus.configmap.fullname" . }}
data:
  prometheus.yml: |
    scrape_configs:
      - job_name: '''akashic-dashboard'''
        static_configs:
          - targets: [''akashic-dashboard'':8080']
```

- [ ] **Step 5: Write observability grafana deployment.yaml**
- [ ] **Step 6: Write observability jaeger deployment.yaml**
- [ ] **Step 7: Write observability alertmanager deployment.yaml**

---
## Task 5: API Gateway sub-chart (Kong)

**Files:**
- Create: `helm/akashic-civics/charts/api-gateway/Chart.yaml`
- Create: `helm/akashic-civics/charts/api-gateway/values.yaml`
- Create: `helm/akashic-civics/charts/api-gateway/templates/kong-deployment.yaml`
- Create: `helm/akashic-civics/charts/api-gateway/templates/kong-service.yaml`
- Create: `helm/akashic-civics/charts/api-gateway/templates/kong-plugins-configmap.yaml`

- [ ] **Step 1: Write api-gateway Chart.yaml**

```yaml
apiVersion: v2
name: api-gateway
description: Kong API gateway with rate limiting, JWT/OAuth2/OIDC auth, schema validation
type: application
version: 0.1.0
appVersion: "3.6"
```

- [ ] **Step 2: Write api-gateway values.yaml**

```yaml
enabled: true
image:
  repository: kong
  tag: "3.6"
jwt:
  issuer: https://auth.akashic-civics.example.com
rateLimit:
  defaultLimit: 100
  defaultPeriod: 60
routes:
  dashboard: /dashboard/*
  api: /api/*
```

- [ ] **Step 3: Write kong-deployment.yaml**

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ include "akashic-civics.api-gateway.fullname" . }}
spec:
  replicas: 2
  selector:
    matchLabels:
      app.kubernetes.io/component: api-gateway
  template:
    metadata:
      labels:
        component: api-gateway
    spec:
      containers:
        - name: kong
          image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
          envFrom:
            - configMapRef:
                name: kong-plugins-configmap
          ports:
            - containerPort: 8000
            - containerPort: 8443
```

- [ ] **Step 4: Write kong-service.yaml**

```yaml
apiVersion: v1
kind: Service
metadata:
  name: {{ include "akashic-civics.api-gateway.fullname" . }}
spec:
  type: ClusterIP
  ports:
    - port: 8000
      targetPort: 8000
      protocol: TCP
      name: proxy
    - port: 8443
      targetPort: 8443
      protocol: TCP
      name: tls
  selector:
    component: api-gateway
```

- [ ] **Step 5: Write kong-plugins-configmap.yaml**

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: {{ include "akashic-civics.api-gateway.fullname" . }}
data:
  kong.conf: |
    plugins = bundled
    rate_limiting = on
    jwt = on
    plugin_server_names = []
