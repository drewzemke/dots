complete -c kctx -f -a '(KUBECONFIG=$__kube_base kubectl config get-contexts -o name 2>/dev/null; echo -)'
