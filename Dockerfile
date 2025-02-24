# Use the official Apache Airflow base image with Python 3.9 and Airflow 2.7.1
# This ensures compatibility with the versions used in your docker-compose.yml
FROM apache/airflow:2.10.5-python3.10

# Set environment variables - these are used by Airflow to configure paths and settings
# AIRFLOW_HOME: The directory where Airflow stores its configuration, logs, and other files
ENV AIRFLOW_HOME=/opt/airflow

# # Copy your project's requirements.txt into the container's Airflow directory
# # This file lists Python packages needed for your project (e.g., pandas, Reddit API clients, etc.)
# COPY requirements.txt /opt/airflow/

# Temporarily switch to the root user to install system-level dependencies
USER root

# Install system packages required for compiling/building Python dependencies:
# Update package lists, install build-essential and libpq-dev, clean up APT cache to reduce image size
# Update the package lists for APT(apt-get update)
# Install essential build tools and PostgreSQL development libraries( apt-get install -y build-essential libpq-dev && )
# Clean up the local repository of retrieved package files(apt-get clean &&)
# Remove APT list files to further reduce image size( rm -rf /var/lib/apt/lists/*)
RUN apt-get update && \
    apt-get install -y build-essential libpq-dev && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Copy only requirements.txt first for caching
COPY requirements.txt $AIRFLOW_HOME/requirements.txt

USER airflow
# Install Python dependencies from requirements.txt
RUN pip install --upgrade pip && \
    pip install -r /opt/airflow/requirements.txt

# Switch back to root to copy project files
USER root

#Copy the rest of the Airflow files(dags, plugins etc)
COPY . $AIRFLOW_HOME

# Set permissions for Airflow directories
RUN chown -R airflow: $AIRFLOW_HOME

# Switch back to the default Airflow user for security best practices
# (Airflow runs as non-root by default in the official image)
USER airflow

# Expose Airflow web server port
EXPOSE 8080

# Default command can be overwritten in docker-compose.yml
CMD ["webserver"]