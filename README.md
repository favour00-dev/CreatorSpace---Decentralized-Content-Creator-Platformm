# CreatorSpace - Decentralized Content Creator Platform

A comprehensive blockchain-based platform that tracks content creation, rewards creative work, and builds creator communities through tokenized incentives and collaborative features.

[![Built with Stacks](https://img.shields.io/badge/Built_with-Stacks-purple.svg)](https://www.stacks.co/)
[![Smart Contract](https://img.shields.io/badge/Smart_Contract-Clarity-orange.svg)](https://clarity-lang.org/)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

## Overview

CreatorSpace empowers content creators by providing a decentralized platform where creative work is transparently valued and rewarded. Through blockchain technology and the CIT (CreatorSpace Inspiration Token) economy, creators earn tokens for publishing content, engaging with the community, collaborating on projects, and achieving creative milestones.

## Key Features

### Content Creation & Publishing
- **Multi-Format Support**: Video, audio, text, and image content categories
- **Difficulty-Based Rewards**: Higher complexity content earns bonus tokens
- **Time Investment Tracking**: Recognition for effort through creation time logging
- **Public/Private Content**: Flexible visibility controls for creator content
- **Content Categorization**: Structured categories with audience reach and monetization metrics

### Tokenized Reward System
- **Publication Rewards**: 35 CIT for publishing content
- **Engagement Rewards**: 20 CIT for both creators and users who engage
- **Collaboration Rewards**: 75 CIT for successful project partnerships
- **Milestone Achievements**: 90 CIT for reaching creator goals
- **Community Support**: 45 CIT for organizing challenges and events

### Creator Collaboration System
- **Project Partnerships**: Formal collaboration proposals with revenue splitting
- **Co-Creation Support**: Multiple collaboration types including remixes and features
- **Status Tracking**: Proposed, active, and completed collaboration states
- **Final Content Linking**: Direct connection between collaborations and published results

### Community Engagement
- **Quality-Based Interactions**: 1-10 scale interaction quality ratings
- **Feedback System**: Detailed feedback text with each engagement
- **Community Challenges**: Creator-organized events with prize pools
- **Milestone Tracking**: Personal goal setting and achievement recognition

### Creator Progression
- **Creator Levels**: 1-10 progression system based on activity and quality
- **Reputation Scoring**: Community-driven credibility system
- **Creator Types**: Specialized profiles for artists, writers, musicians, and designers
- **Achievement Badges**: Bronze, silver, and gold tier milestone recognition

## Token Economy (CIT - CreatorSpace Inspiration Token)

### Token Details
- **Name**: CreatorSpace Inspiration Token
- **Symbol**: CIT
- **Decimals**: 6
- **Total Supply**: 600,000 CIT
- **Blockchain**: Stacks

### Reward Structure
```
Content Publishing:       35 CIT (+ 25 CIT bonus for 10+ hour projects)
Engagement (mutual):      20 CIT (to both creator and engager)
Collaboration:           75 CIT (for both initiator and collaborator)
Milestone Achievement:    90 CIT
Community Challenge:      45 CIT (for organizers)
```

## Smart Contract Architecture

### Core Data Structures

#### Creator Profile
```clarity
{
  username: string,
  creator-type: string, // "artist", "writer", "musician", "designer"
  content-published: uint,
  total-views: uint,
  total-likes: uint,
  collaborations: uint,
  community-contributions: uint,
  creator-level: uint, // 1-10
  reputation-score: uint,
  join-date: uint,
  last-activity: uint
}
```

#### Content Piece
```clarity
{
  creator: principal,
  category-id: uint,
  content-title: string,
  content-description: string,
  content-hash: optional-buff,
  creation-time-hours: uint,
  difficulty-rating: uint, // 1-5
  views: uint,
  likes: uint,
  shares: uint,
  publication-date: uint,
  monetized: bool,
  public: bool
}
```

#### Collaboration
```clarity
{
  initiator: principal,
  collaborator: principal,
  project-title: string,
  project-description: string,
  collaboration-type: string, // "co-create", "remix", "feature"
  start-date: uint,
  target-completion: uint,
  revenue-split: uint, // percentage for initiator
  status: string, // "proposed", "active", "completed"
  final-content-id: optional-uint
}
```

### Content Categories

Each category includes structured metadata for better discovery and reward calculation:

| Field | Description | Range |
|-------|-------------|--------|
| Category Name | Descriptive category identifier | String (32 chars) |
| Content Type | Format classification | "video", "audio", "text", "image" |
| Difficulty Level | Creation complexity | 1-5 scale |
| Audience Reach | Potential viewership | 1-10 scale |
| Monetization Potential | Revenue opportunity | 1-5 scale |
| Verified | Admin verification status | Boolean |

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks smart contract development tool
- [Stacks Wallet](https://www.hiro.so/wallet) - For blockchain interactions
- Understanding of Clarity smart contracts

### Installation

1. **Clone the repository**
```bash
git clone https://github.com/yourusername/creatorspace-platform.git
cd creatorspace-platform
```

2. **Install Clarinet**
```bash
curl -L https://github.com/hirosystems/clarinet/releases/download/v1.8.0/clarinet-linux-x64.tar.gz | tar xz
mv clarinet /usr/local/bin/
```

3. **Initialize project**
```bash
clarinet new creatorspace-project
cd creatorspace-project
# Copy contract to contracts/creatorspace.clar
```

### Deployment

1. **Test the contract**
```bash
clarinet test
```

2. **Deploy to devnet**
```bash
clarinet integrate
```

3. **Deploy to testnet/mainnet**
```bash
clarinet deployment apply -p testnet
```

## Usage Examples

### Create a Content Category
```clarity
;; Add a new video tutorial category
(contract-call? .creatorspace add-content-category
  "tutorial-videos"
  "video"
  u3  ;; medium difficulty
  u8  ;; high audience reach
  u4  ;; good monetization potential
)
```

### Publish Content
```clarity
;; Publish a music composition
(contract-call? .creatorspace publish-content
  u1  ;; category ID
  "Ambient Soundscape #1"
  "A 10-minute ambient composition featuring field recordings and synthesized textures, created for meditation and focus."
  u12 ;; 12 hours creation time
  u4  ;; high difficulty
  true ;; make public
)
```

### Engage with Content
```clarity
;; Like and provide feedback on content
(contract-call? .creatorspace engage-with-content
  u1     ;; content ID
  "like"
  u9     ;; high quality interaction
  "Beautiful composition! The layering of sounds creates such a peaceful atmosphere."
)
```

### Propose a Collaboration
```clarity
;; Propose a remix collaboration
(contract-call? .creatorspace propose-collaboration
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 ;; collaborator address
  "Ambient Remix Project"
  "I'd love to create a remix of your ambient track with added percussion and bass elements"
  "remix"
  u2160000 ;; target completion in ~15 days
  u60      ;; 60% revenue split to initiator
)
```

### Accept a Collaboration
```clarity
;; Accept a collaboration proposal
(contract-call? .creatorspace accept-collaboration u1)
```

### Set Personal Milestones
```clarity
;; Set a content creation milestone
(contract-call? .creatorspace set-creator-milestone
  "content"
  "Publish 50 Original Compositions"
  u50    ;; target: 50 pieces
  "gold" ;; gold tier badge
)
```

### Update Milestone Progress
```clarity
;; Update progress toward milestone
(contract-call? .creatorspace update-milestone-progress
  "content"
  u25 ;; current progress: 25 pieces
)
```

### Create Community Challenge
```clarity
;; Organize a community creation challenge
(contract-call? .creatorspace create-community-challenge
  "30-Day Music Challenge"
  "electronic"
  "Create and share one electronic music piece every day for 30 days. All genres welcome!"
  u30   ;; 30 days duration
  u100  ;; max 100 participants
  u500  ;; 500 CIT prize pool
)
```

## Core Functions

### Content Management
- `publish-content(...)` - Create and publish new content
- `engage-with-content(...)` - Interact with creator content
- `get-content-piece(content-id)` - Retrieve content details
- `add-content-category(...)` - Create new content categories

### Collaboration System
- `propose-collaboration(...)` - Initiate creator partnerships
- `accept-collaboration(collab-id)` - Accept collaboration proposals
- `get-collaboration(collab-id)` - View collaboration details

### Creator Development
- `set-creator-milestone(...)` - Define personal achievement goals
- `update-milestone-progress(...)` - Track progress and claim rewards
- `get-creator-milestone(...)` - View milestone status

### Community Building
- `create-community-challenge(...)` - Organize creator events
- `get-community-challenge(challenge-id)` - View challenge details
- `update-creator-username(username)` - Update profile information

### Token Operations
- `get-balance(user)` - Check CIT token balance
- `transfer(...)` - Send tokens between users
- `get-total-supply()` - View total token circulation

## Creator Progression System

### Level Advancement
- **Content Publication**: Difficulty-based level increases
- **Community Engagement**: Reputation score improvements
- **Collaboration Participation**: Multi-creator project bonuses
- **Milestone Achievements**: Significant progression rewards

### Reputation Building
- **Content Creation**: +10 reputation per published piece
- **Community Engagement**: +3 reputation per quality interaction
- **Collaboration**: +15 reputation for proposal, +12 for acceptance
- **Milestone Achievement**: +25 reputation per completed goal

### Quality Recognition
- **Effort Bonuses**: Extra rewards for high time investment (10+ hours)
- **Interaction Quality**: 1-10 scale ratings for engagement depth
- **Community Feedback**: Detailed text feedback system
- **Badge Tiers**: Bronze, silver, and gold achievement levels

## Access Controls & Requirements

### Content Publishing
- Open to all creators
- No reputation requirements for basic publishing
- Bonus rewards for high-effort content

### Collaboration Features
- Open proposals to any creator
- Revenue split negotiation (0-100%)
- Status tracking throughout project lifecycle

### Community Challenges
- Requires 200+ reputation score to organize
- Prize pool contribution from organizer
- Maximum participant limits

## Security Features

### Input Validation
- String length limits for all text fields
- Numeric range validation for ratings and metrics
- Content type verification against valid categories
- Time-based validation for collaboration deadlines

### Access Control
- Creator-only content engagement restrictions
- Collaborator-specific acceptance permissions
- Owner-only administrative functions
- Self-interaction prevention mechanisms

### Anti-Gaming Measures
- Unique engagement tracking (one per user per content)
- Reputation requirements for community features
- Quality-based reward calculations
- Progress validation for milestone claims

### Error Handling
```clarity
u100: Owner-only access violation
u101: Requested resource not found
u102: Duplicate resource creation attempt
u103: Unauthorized action
u104: Invalid input parameters
u105: Insufficient token balance
u106: Private content access denied
u107: Invalid duration parameters
```

## Community Features

### Content Discovery
- Category-based browsing
- Difficulty and audience reach filters
- Creator type specialization
- Public/private visibility controls

### Engagement Tracking
- View, like, and share metrics
- Quality-rated interactions
- Detailed feedback system
- Creator notification system

### Challenge System
- Theme-based community events
- Participant tracking and management
- Prize pool distribution
- Event duration management

## Development Roadmap

### Phase 1: Core Platform
- Smart contract deployment
- Basic content publishing system
- Creator profile management
- Token reward mechanism

### Phase 2: Enhanced Collaboration
- Advanced collaboration tools
- Revenue sharing automation
- Multi-creator project support
- Collaboration analytics

### Phase 3: Community Growth
- Mobile application development
- Enhanced discovery algorithms
- Creator verification system
- Advanced analytics dashboard

### Phase 4: Ecosystem Expansion
- Cross-platform content syndication
- NFT integration for content ownership
- Governance system implementation
- Enterprise creator programs

## Testing

```bash
# Run all tests
clarinet test

# Test specific functionality
clarinet test tests/content_publishing_test.ts
clarinet test tests/collaboration_test.ts
clarinet test tests/milestone_system_test.ts
clarinet test tests/community_challenge_test.ts

# Validate contract
clarinet check
```

## API Reference

### Read-Only Functions
- `get-creator-profile(creator)` - Creator information and statistics
- `get-content-category(category-id)` - Category metadata
- `get-content-piece(content-id)` - Content details and metrics
- `get-content-engagement(content-id, user)` - Engagement records
- `get-collaboration(collab-id)` - Collaboration project details
- `get-creator-milestone(creator, milestone-type)` - Milestone progress
- `get-community-challenge(challenge-id)` - Challenge information

### Write Functions
- Content creation and publishing functions
- Community engagement and interaction functions
- Collaboration proposal and management functions
- Milestone setting and progress tracking functions
- Community challenge organization functions
- Profile and preference management functions

## Contributing

We welcome contributions from creators, developers, and community members!

### Development Guidelines
1. Fork the repository and create feature branches
2. Write comprehensive tests for new functionality
3. Follow Clarity coding standards and best practices
4. Update documentation for new features
5. Submit pull requests with detailed descriptions

### Contribution Areas
- Smart contract enhancements
- User interface development
- Mobile application features
- Documentation improvements
- Community feedback integration

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support & Community

- **Documentation**: [docs.creatorspace.io](https://docs.creatorspace.io)
- **Discord**: [Join our creator community](https://discord.gg/creatorspace)
- **Twitter**: [@CreatorSpacePlatform](https://twitter.com/creatorspaceplatform)
- **Email**: support@creatorspace.io

## Acknowledgments

- Built on Stacks blockchain infrastructure
- Powered by Clarity smart contract language
- Inspired by the creative community worldwide
- Community-driven feature development

---

**Empowering creators through decentralized innovation**
