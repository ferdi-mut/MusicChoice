# MusicChoice

A fan-driven platform for collaborative playlist creation and song ranking systems built on the Stacks blockchain using Clarity smart contracts.

## Overview

MusicChoice enables users to create playlists, add songs, vote on music tracks, and manage collaborative playlists in a decentralized manner. The platform supports both private playlists (managed by creators only) and collaborative playlists where multiple users can contribute songs and vote on tracks.

## Features

- **Playlist Creation**: Create playlists with custom names, descriptions, and collaboration settings
- **Song Management**: Add songs to playlists with title and artist information
- **Voting System**: Vote on songs with upvote (+1), downvote (-1), or neutral (0) options
- **Collaborative Playlists**: Enable multiple users to contribute to shared playlists
- **Access Control**: Manage playlist collaborators and permissions
- **Real-time Tracking**: Track vote counts, song counts, and playlist statistics

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity v2
- **Epoch**: 2.5
- **Testing Framework**: Vitest with Clarinet SDK
- **Development Tools**: TypeScript, Clarinet

## Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet) - Clarity smart contract development environment
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for contract interaction

## Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd MusicChoice
   ```

2. **Navigate to the contract directory**
   ```bash
   cd MusicChoice_contract
   ```

3. **Install dependencies**
   ```bash
   npm install
   ```

4. **Verify Clarinet installation**
   ```bash
   clarinet --version
   ```

## Usage Examples

### Creating a Playlist

```clarity
;; Create a collaborative playlist
(contract-call? .MusicChoice create-playlist
    "My Awesome Playlist"
    "A collection of my favorite tracks"
    true)
```

### Adding Songs

```clarity
;; Add a song to playlist ID 1
(contract-call? .MusicChoice add-song
    u1
    "Bohemian Rhapsody"
    "Queen")
```

### Voting on Songs

```clarity
;; Upvote song ID 1
(contract-call? .MusicChoice vote-song u1 1)

;; Downvote song ID 1
(contract-call? .MusicChoice vote-song u1 -1)

;; Remove vote from song ID 1
(contract-call? .MusicChoice vote-song u1 0)
```

### Managing Collaborators

```clarity
;; Add a collaborator to playlist ID 1
(contract-call? .MusicChoice add-collaborator
    u1
    'ST1HTBVD3JG9C05J7HBJTHGR0GGW7KXW28M5JS8QE)

;; Remove a collaborator
(contract-call? .MusicChoice remove-collaborator
    u1
    'ST1HTBVD3JG9C05J7HBJTHGR0GGW7KXW28M5JS8QE)
```

## Contract Functions

### Public Functions

#### `create-playlist`
Creates a new playlist with specified parameters.

**Parameters:**
- `name` (string-ascii 100): Playlist name
- `description` (string-ascii 500): Playlist description
- `is-collaborative` (bool): Whether the playlist allows collaborators

**Returns:** `(response uint uint)` - New playlist ID on success

#### `add-song`
Adds a song to an existing playlist.

**Parameters:**
- `playlist-id` (uint): Target playlist ID
- `title` (string-ascii 200): Song title
- `artist` (string-ascii 100): Artist name

**Returns:** `(response uint uint)` - New song ID on success

**Permissions:** Playlist creator or collaborators (for collaborative playlists)

#### `vote-song`
Casts a vote on a song.

**Parameters:**
- `song-id` (uint): Target song ID
- `vote-value` (int): Vote value (-1, 0, or 1)

**Returns:** `(response bool uint)`

#### `add-collaborator`
Adds a collaborator to a collaborative playlist.

**Parameters:**
- `playlist-id` (uint): Target playlist ID
- `collaborator` (principal): User to add as collaborator

**Returns:** `(response bool uint)`

**Permissions:** Playlist creator only

#### `remove-collaborator`
Removes a collaborator from a playlist.

**Parameters:**
- `playlist-id` (uint): Target playlist ID
- `collaborator` (principal): User to remove

**Returns:** `(response bool uint)`

**Permissions:** Playlist creator only

#### `update-playlist`
Updates playlist settings.

**Parameters:**
- `playlist-id` (uint): Target playlist ID
- `name` (string-ascii 100): New playlist name
- `description` (string-ascii 500): New description
- `is-collaborative` (bool): New collaboration setting

**Returns:** `(response bool uint)`

**Permissions:** Playlist creator only

### Read-Only Functions

#### `get-playlist`
Retrieves playlist information.

**Parameters:**
- `playlist-id` (uint): Playlist ID

**Returns:** `(optional {name: string-ascii, creator: principal, description: string-ascii, is-collaborative: bool, created-at: uint})`

#### `get-song`
Retrieves song information.

**Parameters:**
- `song-id` (uint): Song ID

**Returns:** `(optional {title: string-ascii, artist: string-ascii, playlist-id: uint, added-by: principal, added-at: uint, vote-count: int})`

#### `get-user-vote`
Gets a user's vote for a specific song.

**Parameters:**
- `user` (principal): User address
- `song-id` (uint): Song ID

**Returns:** `int` - Vote value (-1, 0, or 1)

#### `is-collaborator`
Checks if a user is a collaborator on a playlist.

**Parameters:**
- `playlist-id` (uint): Playlist ID
- `user` (principal): User address

**Returns:** `bool`

#### `get-playlist-song-count`
Gets the number of songs in a playlist.

**Parameters:**
- `playlist-id` (uint): Playlist ID

**Returns:** `uint` - Song count

#### `get-playlist-count`
Gets the total number of playlists created.

**Returns:** `uint` - Total playlist count

#### `get-song-count`
Gets the total number of songs added.

**Returns:** `uint` - Total song count

#### `can-add-songs`
Checks if a user can add songs to a playlist.

**Parameters:**
- `playlist-id` (uint): Playlist ID
- `user` (principal): User address

**Returns:** `bool`

## Testing

Run the test suite using the following commands:

```bash
# Run tests once
npm test

# Run tests with coverage and cost analysis
npm run test:report

# Watch for changes and run tests automatically
npm run test:watch

# Run Clarinet check
clarinet check
```

## Deployment Guide

### Local Development

1. **Start Clarinet console**
   ```bash
   clarinet console
   ```

2. **Deploy contract locally**
   ```clarity
   ::deploy_contract MusicChoice
   ```

### Testnet Deployment

1. **Configure testnet settings**
   Edit `settings/Testnet.toml` with your testnet configuration.

2. **Deploy to testnet**
   ```bash
   clarinet deploy --testnet
   ```

### Mainnet Deployment

1. **Configure mainnet settings**
   Edit `settings/Mainnet.toml` with your mainnet configuration.

2. **Deploy to mainnet**
   ```bash
   clarinet deploy --mainnet
   ```

## Error Codes

The contract uses the following error codes:

- `u100`: Owner-only operation attempted by non-owner
- `u101`: Resource not found (playlist or song)
- `u102`: Resource already exists
- `u103`: Unauthorized operation
- `u104`: Invalid input parameters

## Security Considerations

- **Access Control**: Only playlist creators can manage collaborators and update playlist settings
- **Vote Integrity**: Users can only vote once per song, with the ability to change their vote
- **Input Validation**: All string inputs have length limits to prevent abuse
- **Permission Checks**: Proper authorization checks for all sensitive operations

## Data Structure

### Playlists
```clarity
{
    name: (string-ascii 100),
    creator: principal,
    description: (string-ascii 500),
    is-collaborative: bool,
    created-at: uint
}
```

### Songs
```clarity
{
    title: (string-ascii 200),
    artist: (string-ascii 100),
    playlist-id: uint,
    added-by: principal,
    added-at: uint,
    vote-count: int
}
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Run the test suite
6. Submit a pull request

## License

This project is licensed under the ISC License.

## Support

For questions, issues, or contributions, please open an issue in the repository or contact the development team.