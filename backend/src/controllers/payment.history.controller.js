const { stripe } = require('../config/stripe');

/**
 * Controller to retrieve payment history with cursor-based pagination.
 */
const getPaymentHistory = async (req, res, next) => {
  try {
    const limit = parseInt(req.query.limit, 10) || 10;
    const startingAfter = req.query.starting_after || undefined;

    // Fetch the list of PaymentIntents from Stripe
    // Expand the latest_charge to retrieve payment details (like card brand and last4)
    const listParams = {
      limit,
      expand: ['data.latest_charge'],
    };

    if (startingAfter) {
      listParams.starting_after = startingAfter;
    }

    const paymentIntents = await stripe.paymentIntents.list(listParams);

    // Map PaymentIntents to a clean, security-hardened transaction history format
    const transactions = paymentIntents.data.map((pi) => {
      let cardBrand = 'unknown';
      let cardLast4 = 'xxxx';

      // Safely extract card details from the latest charge if expanded
      if (pi.latest_charge && typeof pi.latest_charge === 'object') {
        const paymentMethodDetails = pi.latest_charge.payment_method_details;
        if (paymentMethodDetails && paymentMethodDetails.type === 'card' && paymentMethodDetails.card) {
          cardBrand = paymentMethodDetails.card.brand;
          cardLast4 = paymentMethodDetails.card.last4;
        }
      }

      return {
        id: pi.id,
        amount: pi.amount,
        currency: pi.currency,
        status: pi.status,
        created: pi.created, // Unix timestamp
        cardBrand,
        cardLast4,
        description: pi.description || 'Payment transaction',
      };
    });

    res.status(200).json({
      object: 'list',
      data: transactions,
      hasMore: paymentIntents.has_more,
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getPaymentHistory,
};
