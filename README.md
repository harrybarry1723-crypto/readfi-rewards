## Overview

ReadFi is a revolutionary blockchain-based learning platform that tokenizes education completion through smart contracts. Users earn LITERACY tokens by completing courses, quizzes, and educational milestones, creating an incentivized learning ecosystem.

## 🎯 Core Features

### Course Management
- **Course Creation**: Instructors can create courses with metadata, pricing, and difficulty levels
- **Course Enrollment**: Students can enroll in courses using STX tokens
- **Progress Tracking**: Real-time tracking of student progress through course materials

### Token Rewards System
- **LITERACY Tokens**: Native utility tokens earned through course completion
- **Dynamic Rewards**: Reward amounts scale based on course difficulty and length
- **Achievement Bonuses**: Extra tokens for perfect scores and quick completion

### Certification System
- **Digital Certificates**: Blockchain-verified completion certificates
- **Achievement Levels**: Bronze, Silver, Gold, and Platinum tiers
- **Reputation Scoring**: Cumulative learning reputation based on completions

### Leaderboard & Gamification
- **Global Rankings**: Top learners by total tokens earned
- **Course-Specific Rankings**: Best performers per course
- **Streak Tracking**: Consecutive learning day rewards

## 🏗️ Smart Contract Architecture

### Main Contract: `literacy-rewards.clar`
- **Course Management Functions**: Create, update, and manage courses
- **Enrollment System**: Handle student enrollments and payments
- **Token Distribution**: Mint and distribute LITERACY tokens as rewards
- **Certificate Issuance**: Generate verifiable completion certificates
- **Leaderboard Management**: Track and rank user achievements

## 📊 Data Structures

### Course Data
```clarity
{
  title: (string-utf8 256),
  description: (string-utf8 512),
  instructor: principal,
  price: uint,
  difficulty: uint,
  total-lessons: uint,
  reward-amount: uint,
  created-at: uint,
  is-active: bool
}
```

### Student Progress
```clarity
{
  course-id: uint,
  student: principal,
  lessons-completed: uint,
  quiz-scores: (list 50 uint),
  completion-percentage: uint,
  enrolled-at: uint,
  completed-at: (optional uint),
  certificate-issued: bool
}
```

### User Profile
```clarity
{
  total-tokens-earned: uint,
  courses-completed: uint,
  current-streak: uint,
  achievement-level: (string-ascii 20),
  reputation-score: uint,
  join-date: uint
}
```

## 🚀 Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for testing
- Node.js for running tests

### Installation
```bash
git clone <repository-url>
cd readfi-rewards
clarinet check
```

### Running Tests
```bash
clarinet test
```

### Deployment
```bash
clarinet deploy --testnet
```

## 💡 Usage Examples

### Creating a Course
```clarity
(contract-call? .literacy-rewards create-course 
  u"Blockchain Fundamentals" 
  u"Learn the basics of blockchain technology" 
  u1000000 ;; 1 STX price
  u1 ;; Beginner difficulty
  u10 ;; 10 lessons
  u500) ;; 500 LITERACY token reward
```

### Enrolling in a Course
```clarity
(contract-call? .literacy-rewards enroll-in-course u1)
```

### Completing a Lesson
```clarity
(contract-call? .literacy-rewards complete-lesson u1 u1 u95) ;; course-id, lesson-id, score
```

## 🎯 Token Economics

### LITERACY Token Distribution
- **Course Completion**: 100-1000 tokens based on difficulty
- **Perfect Scores**: 25% bonus tokens
- **Streak Bonuses**: 10% extra for 7+ day streaks
- **Referral Rewards**: 50 tokens for successful referrals

### Achievement Levels
- **Bronze**: 0-999 tokens
- **Silver**: 1000-4999 tokens  
- **Gold**: 5000-14999 tokens
- **Platinum**: 15000+ tokens

## 📈 Roadmap

- [ ] Multi-language course support
- [ ] NFT certificates for premium courses
- [ ] DAO governance for platform decisions
- [ ] Mobile app integration
- [ ] Corporate training partnerships

## 🤝 Contributing

We welcome contributions! Please read our contributing guidelines and submit pull requests for any improvements.

## 📄 License

MIT License - see LICENSE file for details.

## 🔗 Links

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity/)
- [Project Website](https://readfi.io)

---

*Building the future of blockchain education, one lesson at a time.* 🚀📚