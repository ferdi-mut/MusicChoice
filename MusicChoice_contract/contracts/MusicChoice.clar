
;; title: MusicChoice
;; version: 1.0.0
;; summary: A fan-driven platform for collaborative playlist creation and song ranking systems
;; description: This contract enables users to create playlists, add songs, vote on songs, and manage collaborative playlists

;; traits
;;

;; token definitions
;;

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))

;; data vars
(define-data-var playlist-id-nonce uint u0)
(define-data-var song-id-nonce uint u0)

;; data maps
;; Playlists: playlist-id -> {name, creator, description, is-collaborative, created-at}
(define-map playlists uint {
    name: (string-ascii 100),
    creator: principal,
    description: (string-ascii 500),
    is-collaborative: bool,
    created-at: uint
})

;; Songs: song-id -> {title, artist, playlist-id, added-by, added-at, vote-count}
(define-map songs uint {
    title: (string-ascii 200),
    artist: (string-ascii 100),
    playlist-id: uint,
    added-by: principal,
    added-at: uint,
    vote-count: int
})

;; User votes: {user, song-id} -> vote-value (-1, 0, 1)
(define-map user-votes {user: principal, song-id: uint} int)

;; Playlist collaborators: {playlist-id, user} -> is-collaborator
(define-map playlist-collaborators {playlist-id: uint, user: principal} bool)

;; Playlist song count: playlist-id -> count
(define-map playlist-song-count uint uint)

;; public functions

;; Create a new playlist
(define-public (create-playlist (name (string-ascii 100)) (description (string-ascii 500)) (is-collaborative bool))
    (let
        (
            (new-playlist-id (+ (var-get playlist-id-nonce) u1))
        )
        (map-set playlists new-playlist-id {
            name: name,
            creator: tx-sender,
            description: description,
            is-collaborative: is-collaborative,
            created-at: block-height
        })
        (var-set playlist-id-nonce new-playlist-id)
        (map-set playlist-song-count new-playlist-id u0)
        (ok new-playlist-id)
    )
)

;; Add a song to a playlist
(define-public (add-song (playlist-id uint) (title (string-ascii 200)) (artist (string-ascii 100)))
    (let
        (
            (playlist (unwrap! (map-get? playlists playlist-id) err-not-found))
            (new-song-id (+ (var-get song-id-nonce) u1))
            (current-count (default-to u0 (map-get? playlist-song-count playlist-id)))
        )
        (asserts! (or
            (is-eq tx-sender (get creator playlist))
            (and (get is-collaborative playlist) (is-collaborator playlist-id tx-sender))
        ) err-unauthorized)

        (map-set songs new-song-id {
            title: title,
            artist: artist,
            playlist-id: playlist-id,
            added-by: tx-sender,
            added-at: block-height,
            vote-count: 0
        })
        (var-set song-id-nonce new-song-id)
        (map-set playlist-song-count playlist-id (+ current-count u1))
        (ok new-song-id)
    )
)

;; Vote on a song (-1 for downvote, 0 for neutral/remove vote, 1 for upvote)
(define-public (vote-song (song-id uint) (vote-value int))
    (let
        (
            (song (unwrap! (map-get? songs song-id) err-not-found))
            (previous-vote (default-to 0 (map-get? user-votes {user: tx-sender, song-id: song-id})))
            (vote-diff (- vote-value previous-vote))
            (new-vote-count (+ (get vote-count song) vote-diff))
        )
        (asserts! (or (is-eq vote-value -1) (is-eq vote-value 0) (is-eq vote-value 1)) err-invalid-input)

        (map-set user-votes {user: tx-sender, song-id: song-id} vote-value)
        (map-set songs song-id (merge song {vote-count: new-vote-count}))
        (ok true)
    )
)

;; Add a collaborator to a playlist
(define-public (add-collaborator (playlist-id uint) (collaborator principal))
    (let
        (
            (playlist (unwrap! (map-get? playlists playlist-id) err-not-found))
        )
        (asserts! (is-eq tx-sender (get creator playlist)) err-unauthorized)
        (asserts! (get is-collaborative playlist) err-invalid-input)

        (map-set playlist-collaborators {playlist-id: playlist-id, user: collaborator} true)
        (ok true)
    )
)

;; Remove a collaborator from a playlist
(define-public (remove-collaborator (playlist-id uint) (collaborator principal))
    (let
        (
            (playlist (unwrap! (map-get? playlists playlist-id) err-not-found))
        )
        (asserts! (is-eq tx-sender (get creator playlist)) err-unauthorized)

        (map-delete playlist-collaborators {playlist-id: playlist-id, user: collaborator})
        (ok true)
    )
)

;; Update playlist settings (only creator can do this)
(define-public (update-playlist (playlist-id uint) (name (string-ascii 100)) (description (string-ascii 500)) (is-collaborative bool))
    (let
        (
            (playlist (unwrap! (map-get? playlists playlist-id) err-not-found))
        )
        (asserts! (is-eq tx-sender (get creator playlist)) err-unauthorized)

        (map-set playlists playlist-id (merge playlist {
            name: name,
            description: description,
            is-collaborative: is-collaborative
        }))
        (ok true)
    )
)

;; read only functions

;; Get playlist details
(define-read-only (get-playlist (playlist-id uint))
    (map-get? playlists playlist-id)
)

;; Get song details
(define-read-only (get-song (song-id uint))
    (map-get? songs song-id)
)

;; Get user's vote for a song
(define-read-only (get-user-vote (user principal) (song-id uint))
    (default-to 0 (map-get? user-votes {user: user, song-id: song-id}))
)

;; Check if user is a collaborator
(define-read-only (is-collaborator (playlist-id uint) (user principal))
    (default-to false (map-get? playlist-collaborators {playlist-id: playlist-id, user: user}))
)

;; Get playlist song count
(define-read-only (get-playlist-song-count (playlist-id uint))
    (default-to u0 (map-get? playlist-song-count playlist-id))
)

;; Get current playlist ID nonce (for getting the total number of playlists)
(define-read-only (get-playlist-count)
    (var-get playlist-id-nonce)
)

;; Get current song ID nonce (for getting the total number of songs)
(define-read-only (get-song-count)
    (var-get song-id-nonce)
)

;; Check if user can add songs to playlist
(define-read-only (can-add-songs (playlist-id uint) (user principal))
    (match (map-get? playlists playlist-id)
        playlist (or
            (is-eq user (get creator playlist))
            (and (get is-collaborative playlist) (is-collaborator playlist-id user))
        )
        false
    )
)

;; private functions
;;

