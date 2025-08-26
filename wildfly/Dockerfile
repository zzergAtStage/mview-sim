FROM jboss/wildfly:22.0.1.Final

# Switch to root to create directories and set permissions
USER root

# Create necessary directories
RUN mkdir -p /opt/jboss/wildfly/ext-libs /opt/jboss/wildfly/init

# Copy Oracle JDBC driver
COPY ojdbc/ojdbc8.jar /opt/jboss/wildfly/ext-libs/

# Copy CLI script
COPY add-ds.cli /opt/jboss/wildfly/init/

# Copy startup script with correct permissions
COPY start-wildfly.sh /opt/jboss/wildfly/bin/start-wildfly.sh
RUN chmod +x /opt/jboss/wildfly/bin/start-wildfly.sh

# Create management user (for development only)
RUN /opt/jboss/wildfly/bin/add-user.sh admin admin123 --silent

# Fix ownership of all files
RUN chown -R jboss:jboss /opt/jboss/wildfly/ext-libs /opt/jboss/wildfly/init /opt/jboss/wildfly/bin/start-wildfly.sh

# Switch back to jboss user
USER jboss

CMD ["/opt/jboss/wildfly/bin/start-wildfly.sh"]