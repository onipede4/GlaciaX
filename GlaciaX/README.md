# GlaciaX - Mystical Crystal Communication Network

A mystical crystal communication network built on the Stacks blockchain using Clarity smart contracts. GlaciaX allows users to forge, attune to, and resonate with magical crystals in a decentralized mystical ecosystem.

## 🔮 Overview

GlaciaX creates a fantasy-themed social network where users (called "channelers") can:
- **Forge** new crystals with unique properties and incantations
- **Attune** to crystals to unlock their power
- **Resonate** with crystals to show appreciation
- **Report Discord** when crystals are misused
- **Curse** crystals to remove them from circulation

## ✨ Features

### Core Functionality
- **Crystal Forging**: Create new crystals with customizable properties
- **Crystal Attunement**: Connect with crystals once they've manifested
- **Crystal Resonance**: Show appreciation for crystals (similar to "likes")
- **Guardian System**: Optional protection mechanism for crystals
- **Manifestation Delays**: Time-locked crystal activation
- **Random Discovery**: Find random unattuned crystals

### Crystal Properties
Each crystal contains:
- **Channeler**: The creator's address
- **Incantation**: A message or spell (up to 256 characters)
- **Manifestation Height**: Block height when the crystal becomes active
- **Sacred Status**: Boolean flag for special crystals
- **Attuned Status**: Whether someone has attuned to it
- **Cursed Status**: Whether the crystal has been cursed
- **Guardian**: Optional protective principal
- **Resonances**: Number of positive interactions
- **Discord**: Number of negative reports
- **Crystal Form**: Element type (earth, water, fire)

### Crystal Essence
Additional metadata including:
- **Runic Name**: Crystal identifier (up to 64 characters)
- **Arcane Spell**: Extended description (up to 256 characters)
- **Birth Height**: Block when created
- **Last Pulse**: Last interaction block
- **Elements**: List of up to 5 elemental properties

## 🚀 Getting Started

### Prerequisites
- Stacks wallet
- STX tokens for transaction fees
- Access to Stacks blockchain

### Contract Constants
- **Crystal Sage**: Contract deployer with admin privileges
- **Max Rune Length**: 64 characters
- **Max Spell Length**: 256 characters
- **Manifest Time Range**: 1-52560 blocks (approximately 1 week to 1 year)
- **Crystal Forms**: "earth", "water", "fire"

## 📖 API Reference

### Public Functions

#### `forge-crystal`
Creates a new crystal with specified properties.

**Parameters:**
- `incantation` (string-ascii 256): The crystal's main message
- `runic-name` (string-ascii 64): Crystal identifier
- `arcane-spell` (string-ascii 256): Extended description
- `crystal-form` (string-ascii 5): Element type ("earth", "water", "fire")
- `manifest-time` (uint): Blocks until activation (1-52560)
- `sacred` (bool): Whether crystal is sacred
- `guardian` (optional principal): Protective address
- `elements` (list): Up to 5 elemental properties

**Returns:** Crystal ID (uint)

#### `attune-crystal`
Attune to a manifested crystal.

**Parameters:**
- `crystal-id` (uint): Target crystal ID

**Returns:** Success boolean

#### `resonate-crystal`
Show appreciation for a crystal.

**Parameters:**
- `crystal-id` (uint): Target crystal ID

**Returns:** Success boolean

#### `report-discord`
Report inappropriate crystal content.

**Parameters:**
- `crystal-id` (uint): Target crystal ID

**Returns:** Success boolean

#### `curse-crystal`
Remove a crystal from circulation (channeler or sage only).

**Parameters:**
- `crystal-id` (uint): Target crystal ID

**Returns:** Success boolean

#### `find-random-crystal`
Discover a random crystal in the network.

**Returns:** Random crystal data

#### `toggle-nexus-dormancy`
Enable/disable the entire network (sage only).

**Returns:** Success boolean

### Read-Only Functions

#### `get-crystal-details`
Retrieve full crystal information (if manifested).

**Parameters:**
- `crystal-id` (uint): Crystal ID

**Returns:** Crystal and essence data

#### `get-channeler-stats`
Get user statistics.

**Parameters:**
- `channeler` (principal): User address

**Returns:** User statistics object

#### `get-total-crystals`
Get total number of crystals in the network.

**Returns:** Total count (uint)

#### `is-crystal-resonated-by-channeler`
Check if a user has resonated with a crystal.

**Parameters:**
- `crystal-id` (uint): Crystal ID
- `channeler` (principal): User address

**Returns:** Boolean result

## 🛡️ Security Features

### Access Control
- **Crystal Sage**: Admin privileges for network management
- **Guardian System**: Optional crystal protection
- **Channeler Ownership**: Crystal creators have special rights

### Validation
- Input sanitization for all string parameters
- Length validation for names and spells
- Element type validation
- Manifestation time bounds checking

### Error Handling
Comprehensive error codes including:
- `err-not-sage` (100): Insufficient privileges
- `err-crystal-attuned` (101): Crystal already attuned
- `err-still-manifesting` (102): Crystal not yet active
- `err-crystal-shattered` (103): Crystal doesn't exist
- `err-crystal-cursed` (109): Crystal is cursed
- And more...

## 📊 Statistics Tracking

The contract tracks:
- **Per-user stats**: Crystals forged, attuned, resonances cast
- **Crystal metrics**: Resonance count, discord reports
- **Network stats**: Total crystals, active crystals

## 🎮 Usage Examples

### Forge a Basic Crystal
```clarity
(contract-call? .glaciax forge-crystal 
  "May this crystal bring wisdom" 
  "WisdomStone" 
  "A crystal imbued with ancient knowledge"
  "earth" 
  u144 
  false 
  none 
  (list "wisdom" "earth" "stability"))
```

### Attune to a Crystal
```clarity
(contract-call? .glaciax attune-crystal u42)
```

### Resonate with a Crystal
```clarity
(contract-call? .glaciax resonate-crystal u42)
```

## 🔧 Development

### Testing
Test all functions with various inputs to ensure proper validation and error handling.

### Deployment
Deploy to Stacks testnet first, then mainnet after thorough testing.

### Monitoring
Monitor contract events and user interactions for network health.

## 🌟 Advanced Features

### Manifestation System
Crystals have a time-delay before activation, creating anticipation and preventing spam.

### Guardian Protection
Crystals can be protected by designated guardians who control access.

### Random Discovery
Users can discover random crystals, encouraging exploration.

### Curse Mechanism
Inappropriate content can be removed through the curse system.

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Test thoroughly on Stacks testnet
4. Submit a pull request
