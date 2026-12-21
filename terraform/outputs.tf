output "cluster_name" {
  description = "EKS cluster name"
  value       = module.eks.cluster_name
}

output "aws_region" {
  description = "AWS region"
  value       = var.aws_region
}

output "configure_kubectl" {
  description = "Command to configure kubectl against the EKS cluster"
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${module.eks.cluster_name}"
}

output "argocd_port_forward" {
  description = "Command to open Argo CD UI locally"
  value       = "kubectl port-forward svc/argocd-server -n argocd 8080:80"
}

output "argocd_password_cmd" {
  description = "Command to read the initial Argo CD admin password"
  value       = "kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo"
}

output "ingress_hostname_cmd" {
  description = "Command to print the public AWS NLB hostname of ingress-nginx"
  value       = "kubectl get svc ingress-nginx-controller -n ingress-nginx -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'; echo"
}
