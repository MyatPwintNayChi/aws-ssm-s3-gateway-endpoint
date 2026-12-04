# Packer plugin

https://developer.hashicorp.com/packer/integrations/hashicorp/amazon

### Install packer plugin

```
packer plugins install github.com/hashicorp/amazon
```

```
Installed plugin github.com/hashicorp/amazon v1.8.4 in "/Users/myatpwintnaychi/.config/packer/plugins/github.com/hashicorp/amazon/packer-plugin-amazon_v1.8.4_x5.0_darwin_arm64"
```

### Verify

```
packer plugins installed
```

### Expected Output

```
/Users/myatpwintnaychi/.config/packer/plugins/github.com/hashicorp/amazon/packer-plugin-amazon_v1.8.4_x5.0_darwin_arm64
```

### Build Packer Image

```
packer build -var-file="variables.pkrvars.hcl" .
```
