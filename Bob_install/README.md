# Bob LPAR Provisioning
Steps:
cd /home/tcbot/Bob_install
git clone  git@github.ibm.com:Nithin-J/bob-lpar-provisioning.git
git pull origin .

Task : Bob-focused adaptation of the LPAR provisioning workflow for use from Bob Shell.

## Purpose

This folder converts the useful workflow concepts from `roo-cline-prototype/` into Bob Shell-compatible assets:

- project-specific custom modes in `.bob/custom_modes.yaml`
- shared workspace instructions in `.bob/rules/`
- mode-specific instructions in `.bob/rules-{mode-slug}/`

This is intended for **Bob Shell-driven guidance and orchestration**, not as a hardened production provisioning API.

## Included Bob Agents

- `lpar-orchestrator`
- `lpar-provisioner`
- `aix-installer`
- `rhel-installer`
- `validation-agent`

## How to use from Bob Shell

From this folder:

```bash
cd bob-lpar-provisioning
bob
```

Start directly in a mode:

```bash
bob --chat-mode=lpar-orchestrator
bob --chat-mode=lpar-provisioner
bob --chat-mode=aix-installer
bob --chat-mode=rhel-installer
bob --chat-mode=validation-agent
```

Or switch modes interactively:

```bash
/mode lpar-orchestrator
/mode lpar-provisioner
/mode aix-installer
/mode rhel-installer
/mode validation-agent
```

## Recommended workflow

1. Start in `lpar-orchestrator`
2. Gather or paste the requested LPAR specification
3. Move to `lpar-provisioner` for provisioning planning or execution guidance
4. Move to `aix-installer` or `rhel-installer`
5. Finish with `validation-agent`

## How it works

Bob Shell agents read your WLA configuration files directly:
- `system_inputs.yml` - HMC, VIOS, credentials
- `lpar_provision_vars.yml` - LPAR specifications
- `hosts` - Network, NIM server, LPAR credentials

No conversion needed - just point Bob to your WLA config directory!

## Current scope

This provides:
- Multi-agent orchestration system
- Direct WLA config integration
- Terminal-oriented workflow guidance
- Real-time logging and monitoring

This does **not** yet provide:
- Persistent job state
- Production API endpoints
- Hardened HMC/NIM/PXE integrations
