# Blinded response coding

Two fresh language-model instances (GPT-6.3 Astra and Claude Opus 5.5) independently read all responses in the first and second random orders from `blind.R`. Each saw only the response identifier and free text, the prompt summary and the locked category definitions. The files record A for nonsensical or bot-like responses, B for intelligible responses that did not follow the instruction, and C otherwise. Each line corresponds to one CSV record. The text and identifiers remain outside the deposit.

The two coders agreed on every item. Neither assigned A, so Cohen’s kappa for A is undefined and no adjudication was needed. The hashes were recorded before fitting the T1-05 models. Replay verifies them and uses the saved decisions.
