# Threat Model (STRIDE)

**Spoofing**: Database protected via authentication  
**Tampering**: CI/CD uses integrity checks  
**Repudiation**: Logs stored in API  
**Information Disclosure**: Secrets not stored in repo  
**Denial of Service**: NGINX rate limiting recommended  
**Elevation of Privilege**: Non-root container user  
