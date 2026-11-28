{{- define "akashic-civics.security.mtls-networkpolicy.fullname" -}}
{{- if .Values.mtls.fullnameOverride }}
{{- .Values.mtls.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{- define "akashic-civics.security.labels" -}}
helm.sh/chart: {{ include "akashic-civics.security.chart" . }}
{{ include "akashic-civics.security.name" . }}/managed-by: {{ .Release.Service }}
{{- end }}