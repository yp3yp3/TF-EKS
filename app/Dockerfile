# תמונת בסיס קלילה של משחק 2048 מבוססת Nginx (Linux/amd64, ~8MB)
FROM kubespheredev/2048:latest

# תווית תקנית שמקשרת את החבילה ב-GHCR (ghcr.io/yp3yp3/tf-eks) ישירות לריפו הזה
# כך GITHUB_TOKEN יכול לדחוף תמונות ללא הגדרת סודות נוספים
LABEL org.opencontainers.image.source="https://github.com/yp3yp3/TF-EKS"

# העתקת קובץ הגרסה (לדוגמה v1.0 או v2.0) אל תוך הקונטיינר לצורך הזרקה ל-HTML
COPY version.txt /tmp/version.txt

# 1. קוראים את מספר הגרסה ללא תווי סוף שורה (\r\n)
# 2. מעדכנים את תגית <title> בדף הראשי כך שנראה מיד איזו גרסה רצה
# 3. מוסיפים שורת כיתוב בולטת מתחת לכותרת 2048 בדף המשחק
# 4. מוחקים את הקובץ הזמני /tmp/version.txt
RUN VER=$(cat /tmp/version.txt | tr -d '\r\n') && \
    sed -i "s|<title>2048</title>|<title>2048 - DevOps CI/CD ${VER}</title>|" /usr/share/nginx/html/index.html && \
    sed -i "s|<h1 class=\"title\">2048</h1>|<h1 class=\"title\">2048</h1><p style=\"margin:4px 0;font-weight:bold;color:#0075BC;\">DevOps CI/CD Edition (${VER})</p>|" /usr/share/nginx/html/index.html && \
    rm -f /tmp/version.txt
