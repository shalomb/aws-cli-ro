FROM localhost/aws-readonly-base:latest

# Copy the read-only wrapper script
COPY aws-readonly /usr/local/bin/aws
USER root
RUN chmod +x /usr/local/bin/aws
USER awsuser

# Set default command
ENTRYPOINT ["/usr/local/bin/aws"]
CMD ["--help"]