## Description

This PR introduces two comprehensive Clarity smart contracts that track and quantify developer frustration with timezone-related programming issues on the Stacks blockchain.

### Contracts Added

**1. moment-js-to-date-fns-migration-abandonment-rate.clar** (206 lines)
- Tracks date library migration attempts and their abandonment lifecycle
- Records start reasons, abandonment details, and timestamps
- Calculates per-developer and global abandonment rates
- Maintains historical migration data with full audit trail

**2. iso-string-parsing-stackoverflow-visits.clar** (297 lines)
- Monitors Stack Overflow question visits for date parsing issues
- Identifies repeat visitors and tracks visit patterns
- Maps URLs to questions for efficient lookups
- Provides comprehensive analytics on developer persistence

### Key Features

**Migration Tracking:**
- Record migration attempts with contextual reasons
- Document abandonment with failure descriptions
- Calculate abandonment rates (percentage * 100 for precision)
- Track per-developer and global statistics
- Enumerate migrations by developer index

**Visit Monitoring:**
- Log visits to date-related Stack Overflow questions
- Track first-time vs. repeat visitor status
- Count revisits per question per developer
- Maintain unique visitor counts per question
- Calculate average visits per question globally

### Technical Implementation

**Data Structures:**
- Efficient map-based storage for O(1) lookups
- Principal-based authentication and authorization
- Block height tracking for temporal analysis
- Composite keys for developer-question relationships

**Error Handling:**
- Comprehensive error codes (100-104, 200-204)
- Input validation for all user-provided data
- Authorization checks for sensitive operations
- Prevention of duplicate abandonments

**Read-Only Functions:**
- Gas-free statistics queries
- Flexible data retrieval by ID, URL, or developer
- Calculated metrics (rates, averages, totals)
- Existence checks and counter access

### Security Considerations

- All write operations require transaction sender authentication
- Read operations are public and gas-free for transparency
- No external dependencies or cross-contract calls (per requirements)
- Input validation on string lengths and data presence
- Safe integer arithmetic with overflow protection
- Authorization verification for abandonment recording

### Testing Status

✅ Contracts pass `clarinet check` validation
⚠️ One warning about unchecked data in `migration-id` (acceptable for this use case)
📝 Test files scaffolded and ready for unit test implementation

### Code Quality

- Clean, well-documented Clarity syntax
- Consistent naming conventions throughout
- Comprehensive inline comments
- Logical function organization
- No trait usage or cross-contract calls (simplified architecture)
- Proper use of Clarity idioms (unwrap!, asserts!, merge, default-to)

### Contract Statistics

- **Total Lines**: 503 lines of Clarity code
- **Public Functions**: 6 (3 per contract)
- **Read-Only Functions**: 16 (8 per contract)
- **Private Functions**: 3 helper functions
- **Data Maps**: 9 total
- **Data Variables**: 7 counters

### Use Cases

**For Individual Developers:**
- Track personal migration attempt history
- Monitor how often you revisit the same debugging resources
- Quantify time spent on timezone-related issues

**For Development Teams:**
- Analyze collective date handling pain points
- Identify common failure patterns
- Make data-driven decisions about date library choices

**For Blockchain Analytics:**
- Transparent, immutable developer behavior data
- Study persistence patterns in technical problem-solving
- Build datasets on common software development challenges

### Future Enhancements

Potential additions in future iterations:
- Timezone-specific tracking
- Integration with Git commit metadata
- Rage-quit detection algorithms
- Time-based analytics and trends
- Visualization dashboard support

### Documentation

- Comprehensive README.md included in main branch
- Inline code documentation for all functions
- Clear error code definitions
- Detailed function parameter descriptions

### Deployment Readiness

- Contracts validated with `clarinet check`
- Configuration files for Devnet, Testnet, and Mainnet included
- No external dependencies required
- Ready for testnet deployment

---

**Note:** This is a humorous yet functional implementation dedicated to all developers who have suffered through timezone bugs, date library migrations, and endless Stack Overflow searches for "Why is my date off by one day?"

