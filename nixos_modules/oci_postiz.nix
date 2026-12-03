# {
#   config,
#   lib,
#   pkgs,
#   ...
# }:
# let
#   module = "_oci_postiz";
#   description = "Postiz Social Media Manager";
#   inherit (lib) mkEnableOption mkIf;
#
#   host_addr = "10.10.2.1";
#
#   secret = "huly";
#
#   cr_username = "huly";
#   cr_secret = "huly";
#   cr_db = "huly";
#   cr_db_url = "postgres://${cr_username}:${cr_secret}@0.0.0.0:5432/${cr_db}";
#
#   # s3_addr = "s3|http://${host_addr}:${ports.s3_api}?accessKey=${garage.default_access_key}&secretKey=${garage.default_secret_key}&rootBucket=huly&useSSL=false";
#   #INFO: garage needes region to be garage otherwise its error marlformed header
#   s3_addr = "s3|http://${host_addr}:${ports.s3_api}?region=garage&rootBucket=huly&accessKey=${garage.default_access_key}&secretKey=${garage.default_secret_key}";
#   ports = {
#     front = "7070";
#     pulse = "8099";
#     account = "3000";
#     s3_api_admin = "3903";
#     s3_api = "3900";
#     s3_rpc = "3901";
#     s3_web = "3902";
#     collaborator = "3078";
#     transactor = "3333";
#     elasticsearch = "9200";
#     fulltext = "4700";
#     stats = "4900";
#     rekoni = "4004";
#     queue = "9092";
#   };
#
# in
# {
#   options.${module}.enable = mkEnableOption description;
#
#   config = mkIf config.${module}.enable {
#
#     services.redis.servers."postiz" = {
#       enable=true;
#       package = pkgs.valkey;
#       port=6379;
#     };
#
#     virtualisation.oci-containers.containers = {
#       postiz = {
#         image= "ghcr.io/gitroomhq/postiz-app:latest";
#         environment = {
#             #  Required Settings
#             MAIN_URL= "http://localhost:4007";
#             FRONTEND_URL= "http://localhost:4007";
#             NEXT_PUBLIC_BACKEND_URL= "http://localhost:4007/api";
#             JWT_SECRET= "random string that is unique to every install - just type random characters here!";
#             DATABASE_URL= "postgresql://postiz-user:postiz-password@postiz-postgres:5432/postiz-db-local";
#             REDIS_URL= "redis://postiz-redis:6379";
#             BACKEND_INTERNAL_URL= "http://localhost:3000";
#             TEMPORAL_ADDRESS= "temporal:7233";
#             IS_GENERAL= "true";
#             DISABLE_REGISTRATION= "false";
#             RUN_CRON= "true";
#
#             # Storage Settings;
#             STORAGE_PROVIDER= "local";
#             UPLOAD_DIRECTORY= "/uploads";
#             NEXT_PUBLIC_UPLOAD_DIRECTORY= "/uploads";
#         };
#       ports = [ "4007:5000" ];
#       volumes = [
#                   "/srv/volumes/postiz/uploads:/uploads"
#                   "/srv/volumes/postiz/config:/config"
#                 ];
#       dependsOn =  [
#                   "temporal"
#                 ];
#       };
#
#       temporal = {
#         image= "temporalio/auto-setup:1.28.1";
#         environment = {
#               DB="postgres12";
#               DB_PORT="5432";
#               POSTGRES_USER="temporal";
#               POSTGRES_PWD="temporal";
#               POSTGRES_SEEDS="temporal-postgresql";
#               DYNAMIC_CONFIG_FILE_PATH="config/dynamicconfig/development-sql.yaml";
#               ENABLE_ES="true";
#               ES_SEEDS="temporal-elasticsearch";
#               ES_VERSION="v7";
#               TEMPORAL_NAMESPACE="default";
#         };
#
#       ports = [ "7233:7233" ];
#       volumes = [
#                   "/srv/volumes/postiz/temporal/dynamicconfig:/etc/temporal/config/dynamicconfig"
#                 ];
#       };
#
#       temporal_admin_tools = {
#         image= "temporalio/admin-tools:1.28.1-tctl-1.18.4-cli-1.4.1";
#         environment = {
#           TEMPORAL_ADDRESS= "http://${host_addr}:7233";
#           TEMPORAL_CLI_ADDRESS= "http://${host_addr}:7233";
#         };
#       dependsOn =  [
#                   "temporal"
#                 ];
#       };
#
#       temporal_ui = {
#         image = "temporalio/ui:2.34.0";
#         environment = {
#           TEMPORAL_ADDRESS= "http://${host_addr}:7233";
#           TEMPORAL_CORS_ORIGINS= "http://${host_addr}:3000";
#         };
#         ports = [ "7234:8080" ];
#       };
#
# }
