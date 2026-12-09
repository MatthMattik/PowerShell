#ciphers for encrypting tunnel
Write-Output "Checking Supported Symmetric Ciphers..."
ssh -Q cipher

Write-Output ""
Write-Output ""

#ciphers for generating key pairs
Write-Output "Checking Supported Asymmetric Ciphers..."
ssh -Q key