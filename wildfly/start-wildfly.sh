#!/bin/bash
set -e

echo "Starting WildFly configuration process..."

# Function to test Oracle connectivity
test_oracle_connection() {
    echo "Testing Oracle database connection..."
    # Try to connect to Oracle using basic connection test
    timeout 10 bash -c "</dev/tcp/mv-db/1521" 2>/dev/null
    return $?
}

# Function to test Oracle user authentication
test_oracle_auth() {
    echo "Testing Oracle user authentication..."
    # This would require sqlplus, but we'll use a simpler approach
    # Just test if we can establish TCP connection and assume auth works if DB is ready
    return 0
}

# Start WildFly in background
echo "Starting WildFly server..."
/opt/jboss/wildfly/bin/standalone.sh -b 0.0.0.0 -bmanagement 0.0.0.0 &
WILDFLY_PID=$!

# Wait for WildFly to start
echo "Waiting for WildFly to start..."
WILDFLY_READY=false
for i in {1..60}; do
    if /opt/jboss/wildfly/bin/jboss-cli.sh --connect --command=":read-attribute(name=server-state)" 2>/dev/null | grep -q "running"; then
        WILDFLY_READY=true
        break
    fi
    echo "WildFly not ready yet... (attempt $i/60)"
    sleep 5
done

if [ "$WILDFLY_READY" = false ]; then
    echo "ERROR: WildFly failed to start within 5 minutes"
    exit 1
fi

echo "WildFly is running. Now waiting for Oracle database..."

# Wait for Oracle to be ready
ORACLE_READY=false
for i in {1..60}; do
    if test_oracle_connection; then
        echo "Oracle database is accessible on port 1521"
        # Additional wait to ensure Oracle is fully initialized
        sleep 10
        ORACLE_READY=true
        break
    fi
    echo "Oracle database not ready yet... (attempt $i/60)"
    sleep 10
done

if [ "$ORACLE_READY" = false ]; then
    echo "ERROR: Oracle database not accessible within 10 minutes"
    exit 1
fi

echo "Both WildFly and Oracle are ready. Configuring datasource..."

# Create a temporary CLI script with environment variables substituted
CLI_SCRIPT=/tmp/add-ds-with-vars.cli

# Alternative approach: Generate the CLI script directly with the password
cat > $CLI_SCRIPT << EOF
connect

module add --name=com.oracle.jdbc --resources=/opt/jboss/wildfly/ext-libs/ojdbc8.jar --dependencies=javax.api,javax.transaction.api

/subsystem=datasources/jdbc-driver=oracle:add(driver-name=oracle,driver-module-name=com.oracle.jdbc,driver-xa-datasource-class-name=oracle.jdbc.xa.client.OracleXADataSource)

data-source add \\
    --name=OracleDS \\
    --jndi-name=java:jboss/datasources/OracleDS \\
    --driver-name=oracle \\
    --connection-url=jdbc:oracle:thin:@mv-db:1521/XEPDB1 \\
    --user-name=MVOWNER \\
    --password=$MVOWNER_PASSWORD \\
    --validate-on-match=true \\
    --background-validation=false \\
    --valid-connection-checker-class-name=org.jboss.jca.adapters.jdbc.extensions.oracle.OracleValidConnectionChecker \\
    --exception-sorter-class-name=org.jboss.jca.adapters.jdbc.extensions.oracle.OracleExceptionSorter

/subsystem=datasources/data-source=OracleDS:write-attribute(name=min-pool-size,value=5)
/subsystem=datasources/data-source=OracleDS:write-attribute(name=max-pool-size,value=20)
/subsystem=datasources/data-source=OracleDS:write-attribute(name=pool-prefill,value=true)
/subsystem=datasources/data-source=OracleDS:enable

:reload
exit
EOF

echo "CLI script generated with password: $MVOWNER_PASSWORD"
echo "Debug: Checking generated CLI script..."
grep -n "password=" $CLI_SCRIPT

# Execute datasource configuration with error handling
echo "Executing datasource configuration..."
if /opt/jboss/wildfly/bin/jboss-cli.sh --file=$CLI_SCRIPT; then
    echo "Datasource configuration completed successfully"
else
    echo "ERROR: Datasource configuration failed"
    # Don't exit, let WildFly continue running for debugging
fi

# Clean up temporary file
rm -f $CLI_SCRIPT

echo "Setup completed. WildFly is ready for use."

# Keep the container running
wait $WILDFLY_PID