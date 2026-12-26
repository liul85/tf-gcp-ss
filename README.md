# Launch VM in GCP for SS

The VM is created in Singapore (`asia-southeast1-a`).

1. Create your own project from [GCP console](https://console.cloud.google.com/)
2. Create a service account in this project, then download the keyfile json
3. Run terraform locally
    ```bash
    $ export GOOGLE_APPLICATION_CREDENTIALS=/path/to/gcp.json
    $ terraform init
    $ terraform plan -var 'ss_password=your_ss_password' -var 'project_id=your_project_id'
    $ terraform apply -var 'ss_password=your_ss_password' -var 'project_id=your_project_id'
    ```
4. Apply prints:
    ```bash
    ss_encrypt_method = aes-256-gcm
    ss_server_ip = <reserved address>
    ss_server_port = 443
    ```
5. Point the client at that IP, port, and encryption method.

`e2-micro` in Singapore is billed. The GCP free tier for that machine type is only in the US regions.

The password is passed into the VM startup script. Terraform stores it in local state. `*.tfstate` is gitignored, and the password is marked sensitive so plan output redacts it.

## Notes
> This repo is for learning purpose only, please delete in 24 hours after download.
