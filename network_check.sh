# ! /bin/bash 

# Check instance package manager 
cat /etc/os-release

#install curl if not installed 
sudo dnf install -y nmap-ncat

# Check connectivity to the source database server on port 3306
nc -zv <source_database_endpoint> 3306

# Check local connectivity to the destination database server on port 5432
nc -zv <destination_database_endpoint> 5432

# Secrets Manager endpoint check
nc -zv <secrets_manager_endpoint> 443
