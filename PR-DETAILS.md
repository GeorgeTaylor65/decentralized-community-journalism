## Overview

This PR delivers a comprehensive smart contract platform for decentralized community journalism, enabling citizen journalists to produce hyperlocal news with community funding and editorial oversight.

## Smart Contract: Community Journalism Hub

A complete Clarity smart contract (350 lines) providing:

### Journalist Management
- Citizen journalist registration with specializations
- Reputation scoring system based on published work
- Verification system for credible reporters
- Career tracking with stories completed counter

### Story Lifecycle
- Community members propose stories needing coverage
- Priority voting system for important stories
- Community funding to support investigations
- Journalist assignment by story proposers
- Content submission with content hash storage
- Editorial review and approval workflow
- Publication tracking with timestamps

### Editorial System
- Review workflow for submitted stories
- Feedback mechanism for revisions
- Approval/rejection with documented reasoning
- Automated reputation updates for published work

### Training & Education
- Journalism training program creation
- Capacity management for courses
- Enrollment tracking for participants
- Multiple program types (ethics, investigation, writing)

### Community Engagement
- Story voting to prioritize coverage
- Crowdfunding for investigative reporting
- View counter for published content
- Transparent funding attribution

## Key Features

**Complete Story Management**
- Propose → Vote → Fund → Assign → Submit → Review → Publish
- Status tracking through entire lifecycle
- Multiple funding sources per story
- Vote once per community member per story

**Journalist Development**
- Starting reputation score of 50/100
- +5 reputation per published story (max 100)
- Verification badge from administrators
- Specialization tracking (local govt, education, environment, etc.)

**Quality Assurance**
- Editorial review before publication
- Revision workflow for improvements
- Content hash for article integrity
- Reviewer accountability tracking

**Transparency**
- All funding contributions tracked
- Editorial decisions recorded on-chain
- View counts for impact measurement
- Complete audit trail

## Technical Details

- **Total Lines**: 350 lines of Clarity code
- **Error Handling**: 7 distinct error types
- **Read-Only Functions**: 10 query functions
- **Public Functions**: 11 state-changing operations
- **Private Functions**: 1 helper for stats updates
- **Data Structures**: 8 maps for comprehensive journalism platform

## Testing

Contract passes `clarinet check` with standard warnings for user inputs.

## Use Cases

1. **Local Government Accountability**: Investigative reporting on city/county issues
2. **Community Event Coverage**: Document neighborhood happenings
3. **Public Interest Investigations**: Deep-dive reporting funded by community
4. **Amplifying Local Voices**: Platform for underrepresented perspectives
5. **Media Literacy Education**: Training programs for critical news consumption

## Impact

- Support independent hyperlocal journalism
- Enable community-funded investigations
- Build trust through transparent processes
- Train new generation of citizen journalists
- Create permanent archive of community news
- Resist censorship through decentralization
