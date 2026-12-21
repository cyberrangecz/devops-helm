{{- /* The service re-reads the PAT file on every use, so a rotation must not restart it. */ -}}
{{- /* Optional: NetBird creates the secret after head is installed, and kubelet adds the file then. */ -}}
{{- define "sandbox.netbirdPatSecret" -}}netbird-pat{{- end -}}

{{- define "sandbox.netbirdMount" -}}
{{- if .Values.netbird.clientManagementUrl -}}
{{- $_ := set .Values.mounts "pat" (dict
      "extension" ""
      "mountPath" "/srv/netbird-pat"
      "isOneFile" true
      "subPath" false
      "mode" "0600"
      "type" (dict "secret" (dict "secretName" (include "sandbox.netbirdPatSecret" .) "optional" true))) -}}
{{- end -}}
{{- end -}}
