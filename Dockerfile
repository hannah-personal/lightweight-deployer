FROM alpine:3
RUN apk add --no-cache curl
COPY deployer.sh /deployer.sh
RUN chmod +x /deployer.sh && mkdir /state && chown nobody /state
USER nobody
CMD ["/deployer.sh"]