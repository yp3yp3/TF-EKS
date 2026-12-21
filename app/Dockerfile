FROM kubespheredev/2048:latest
LABEL org.opencontainers.image.source="https://github.com/yp3yp3/TF-EKS"

COPY version.txt /tmp/version.txt
RUN VER=$(cat /tmp/version.txt | tr -d '\r\n') && \
    sed -i "s|<title>2048</title>|<title>2048 - DevOps CI/CD ${VER}</title>|" /usr/share/nginx/html/index.html && \
    sed -i "s|<h1 class=\"title\">2048</h1>|<h1 class=\"title\">2048</h1><p style=\"margin:4px 0;font-weight:bold;color:#0075BC;\">DevOps CI/CD Edition (${VER})</p>|" /usr/share/nginx/html/index.html && \
    rm -f /tmp/version.txt
