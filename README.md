Note: Whenever you add new packages via tlmgr in your Dockerfile, you will need to clear your cache volumes again, otherwise the cache will hide your newly added packages!


```bash
docker run --rm texlive-custom fc-list :lang=fa family
docker volume rm texlive-system-cache texlive-user-cache texlive-var-cache
docker build -t texlive-custom -f Dockerfile .
```
