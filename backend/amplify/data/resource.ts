import { a, defineData, type ClientSchema } from '@aws-amplify/backend';

// El id es el identificador físico estable de la sala, independiente del rótulo.
const schema = a.schema({
  RoomLabel: a.model({
    id: a.id().required(),
    buildingId: a.string().required(),
    floor: a.integer().required(),
    label: a.string().required(),
  }).authorization(allow => [allow.publicApiKey().to(['read'])]),
});

export type Schema = ClientSchema<typeof schema>;
export const data = defineData({
  schema,
  authorizationModes: {
    defaultAuthorizationMode: 'apiKey',
    apiKeyAuthorizationMode: { expiresInDays: 365 },
  },
});
