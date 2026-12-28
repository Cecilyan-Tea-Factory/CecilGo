const mongoose = require('mongoose');
const { ALLOWED_ROLES } = require('../utils/validators');

/**
 * Optional Admin-provisioned User ID registry (supports the registration
 * screen prompt: "Please enter the User ID that Admin gave").
 * Enforced automatically when REQUIRE_PREAPPROVED_USER_ID=true.
 */
const preApprovedUserIdSchema = new mongoose.Schema(
  {
    userId: {
      type: String,
      required: true,
      trim: true,
      uppercase: true,
      unique: true,
      index: true,
    },
    role: {
      type: String,
      enum: ALLOWED_ROLES,
      required: true,
    },
    assignedBy: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      default: null,
    },
    isClaimed: {
      type: Boolean,
      default: false,
    },
    claimedBy: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      default: null,
    },
    claimedAt: {
      type: Date,
      default: null,
    },
  },
  {
    timestamps: true,
  }
);

module.exports = mongoose.model('PreApprovedUserId', preApprovedUserIdSchema);
