You are a senior software engineer, follow the following instructions to migrate auto policies to sureos. currently health is already running on sureos tech stack, so they have all these BO services, where we are writing our policy functionalities.

In sureos/policy-service, there is one api, create-policy in policycontrollerv2
this api should do following things
1. generate policy number
    a. it should use the new dmn, which we created
2. enable multi config
3. update the proposal with policy number and multi config data
3. lock the proposal
4. issue the policy in sureos

Important implementation constraints:
1. Do not make changes in the existing code paths that can impact the health flow.
2. Keep auto-specific behavior isolated behind V2 components.
3. For multi-policy config, use/create the V2 mapper path, such as MultiPolicyMapperV2.
4. For policy number generation, use/create a PolicyUtilV2 path instead of changing health PolicyUtil behavior.
5. For rule-engine request mapping, use/create a RuleEngineMapperV2 path because auto policy number generation needs auto-specific inputs package_id and intermediary_id. Treat auto package_id as the package id resolved from the same header.parameters.packages logic used by the health RuleEngineMapper. Treat intermediary_id 205 as Amazon in the DMN.
6. Existing health DMN/config keys and health policy-number generation should remain backward compatible.
7. For workflow-executer-service create_policy_auto_buy post-payment updates, preserve user full_name/email_id as SureOS user name/email parameters and engine_number/chassis_number as vehicle insured parameters before calling create-policy.

for reference you can refer the existing policycontroller

sure os proposal lock api
curl --location --request PUT 'https://health-proposal-service-migration-uat.internal.ackodev.com/acko/v1/proposal/f90097c1-46d0-4763-948e-40bbf471eeca/status' \
--header 'x-client: auto' \
--header 'Content-Type: application/json' \
--header 'Cookie: <COOKIE_HEADER_REDACTED>' \
--data '{
    "status": "locked",
    "stage" : "payment_successful"
}'

proposal update api
curl --location --request PUT 'https://health-proposal-service-migration-uat.internal.ackodev.com/acko/v1/proposal/f5c9ba22-881c-45a5-a925-0a488deecc79' \
--header 'x-client: auto' \
--header 'Content-Type: application/json' \
--header 'Cookie: <COOKIE_HEADER_REDACTED>' \
--data '{
    "proposal_id": "f5c9ba22-881c-45a5-a925-0a488deecc79",
    "header": {
        "proposal_id": "f5c9ba22-881c-45a5-a925-0a488deecc79",
        "proposal_number": "505202603486180",
        "proposal_version": 1,
        "status": "created",
        "stage": "payment_successful",
        "proposal_data": {
            "policy_id": "e6179dc3-d919-492c-a848-5240338403bc",
            "policy_number": "669028",
            "previous_proposal_ids": [
                {
                    "proposal_id": "35e769b5-3371-4430-aa6b-f4a2ac7bf412",
                    "proposal_version": 6,
                    "cloned_on": "2026-05-15T08:27:16.699+00:00"
                }
            ],
            "previous_proposal_id": "35e769b5-3371-4430-aa6b-f4a2ac7bf412"
        },
        "parameters": {
            "product": {
                "parameter_version": 1,
                "value": "car"
            },
            "origin": {
                "parameter_version": 1,
                "value": "acko_new_car"
            },
            "mobile_verified": {
                "parameter_version": 1,
                "value": true
            },
            "lob": {
                "parameter_version": 1,
                "value": "motor"
            },
            "cloned_by_sureos": {
                "parameter_version": 1,
                "value": false
            },
            "packages":{
                "parameter_version": 1,
                "value": [
                    {
                    "package_id": "private_car_bundled_zero_depreciation_1739437611036"
                    }
                ]
            }
        },
        "created_on": "2026-05-15T08:27:16.699+00:00",
        "updated_on": "2026-05-15T08:27:16.699+00:00",
        "directory_hash": "Acko_auto",
        "client_id": "Acko_auto"
    },
    "plans": [
        {
            "package_id": "private_car_bundled_zero_depreciation_1739437611036",
            "proposal_plan_id": "e3dc789b-25a9-49cf-8253-65027b230d50",
            "sellable_plan_unit_id": "zero_depreciation_private_car",
            "sellable_plan_unit_version": "1",
            "plan_id": "zero_depreciation",
            "version": 2,
            "tags": [
                "trial-auto"
            ],
            "parameters": {},
            "covers": {
                "own_damage": {
                    "cover_id": "own_damage",
                    "version": 1,
                    "status": "ACTIVE",
                    "tags": [
                        "auto-pilot"
                    ]
                }
            },
            "clauses": {},
            "benefits": {},
            "perils": {},
            "damages": {},
            "created_on": "2026-05-15T08:27:16.699+00:00",
            "updated_on": "2026-05-15T08:27:16.714+00:00"
        },
        {
            "package_id": "private_car_bundled_zero_depreciation_1739437611036",
            "proposal_plan_id": "a000cf2b-f202-4ee7-a741-8b6d5ce528da",
            "sellable_plan_unit_id": "consumables_private_car",
            "sellable_plan_unit_version": "1",
            "plan_id": "consumables",
            "version": 2,
            "tags": [
                "trial-auto"
            ],
            "parameters": {},
            "covers": {
                "own_damage": {
                    "cover_id": "own_damage",
                    "version": 1,
                    "status": "ACTIVE",
                    "tags": [
                        "auto-pilot"
                    ]
                }
            },
            "clauses": {},
            "benefits": {},
            "perils": {},
            "damages": {},
            "created_on": "2026-05-15T08:27:16.699+00:00",
            "updated_on": "2026-05-15T08:27:16.714+00:00"
        },
        {
            "package_id": "private_car_bundled_zero_depreciation_1739437611036",
            "proposal_plan_id": "c88edf54-0b47-4c37-a4f1-40f9ff174a56",
            "sellable_plan_unit_id": "engine_protect_private_car",
            "sellable_plan_unit_version": "1",
            "plan_id": "engine_protect",
            "version": 2,
            "tags": [
                "trial-auto"
            ],
            "parameters": {},
            "covers": {
                "own_damage": {
                    "cover_id": "own_damage",
                    "version": 1,
                    "status": "ACTIVE",
                    "tags": [
                        "auto-pilot"
                    ]
                }
            },
            "clauses": {},
            "benefits": {},
            "perils": {},
            "damages": {},
            "created_on": "2026-05-15T08:27:16.699+00:00",
            "updated_on": "2026-05-15T08:27:16.714+00:00"
        },
        {
            "package_id": "private_car_bundled_zero_depreciation_1739437611036",
            "proposal_plan_id": "0030c82b-d02b-4037-bcd5-9a1c357616e3",
            "sellable_plan_unit_id": "electrical_accessories_private_car",
            "sellable_plan_unit_version": "3",
            "plan_id": "electrical_accessories",
            "version": 2,
            "tags": [
                "trial-auto"
            ],
            "parameters": {
                "endorsement_addable": {
                    "plan_parameters_id": "planParameterId-55bf3c34-4b00-4f34-8d6f-4314ffa41178",
                    "parameter_version": 1,
                    "id": "endorsement_addable",
                    "status": "ACTIVE",
                    "version": 1,
                    "data_type": "boolean",
                    "uom": "",
                    "value": true,
                    "directory_hash": "Acko_auto",
                    "client_id": "Acko_auto"
                },
                "endorsement_removable": {
                    "plan_parameters_id": "planParameterId-55bf3c34-4b00-4f34-8d6f-4314ffa41178",
                    "parameter_version": 1,
                    "id": "endorsement_removable",
                    "status": "ACTIVE",
                    "version": 1,
                    "data_type": "boolean",
                    "uom": "",
                    "value": true,
                    "directory_hash": "Acko_auto",
                    "client_id": "Acko_auto"
                }
            },
            "covers": {
                "own_damage": {
                    "cover_id": "own_damage",
                    "version": 1,
                    "status": "ACTIVE",
                    "tags": [
                        "auto-pilot"
                    ]
                }
            },
            "clauses": {},
            "benefits": {},
            "perils": {},
            "damages": {},
            "created_on": "2026-05-15T08:27:16.699+00:00",
            "updated_on": "2026-05-15T08:27:16.714+00:00"
        },
        {
            "package_id": "private_car_bundled_zero_depreciation_1739437611036",
            "proposal_plan_id": "bd9e1887-0af7-4091-81b0-26df8d559e78",
            "sellable_plan_unit_id": "own_damage_private_car",
            "sellable_plan_unit_version": "1",
            "plan_id": "own_damage",
            "version": 2,
            "tags": [
                "trial-auto"
            ],
            "parameters": {},
            "covers": {
                "own_damage": {
                    "cover_id": "own_damage",
                    "version": 1,
                    "status": "ACTIVE",
                    "tags": [
                        "auto-pilot"
                    ]
                }
            },
            "clauses": {},
            "benefits": {},
            "perils": {},
            "damages": {},
            "created_on": "2026-05-15T08:27:16.699+00:00",
            "updated_on": "2026-05-15T08:27:16.714+00:00"
        },
        {
            "package_id": "private_car_bundled_zero_depreciation_1739437611036",
            "proposal_plan_id": "b63d6007-3465-46bb-9e05-1987bef61cce",
            "sellable_plan_unit_id": "pa_unnamed_passenger_private_car",
            "sellable_plan_unit_version": "2",
            "plan_id": "pa_unnamed_passenger",
            "version": 2,
            "tags": [
                "trial-auto"
            ],
            "parameters": {
                "endorsement_addable": {
                    "plan_parameters_id": "planParameterId-b43ebb58-792a-46e4-be80-35473b2ce6db",
                    "parameter_version": 1,
                    "id": "endorsement_addable",
                    "status": "ACTIVE",
                    "version": 1,
                    "data_type": "boolean",
                    "uom": "",
                    "value": true,
                    "directory_hash": "Acko_auto",
                    "client_id": "Acko_auto"
                },
                "endorsement_removable": {
                    "plan_parameters_id": "planParameterId-b43ebb58-792a-46e4-be80-35473b2ce6db",
                    "parameter_version": 1,
                    "id": "endorsement_removable",
                    "status": "ACTIVE",
                    "version": 1,
                    "data_type": "boolean",
                    "uom": "",
                    "value": true,
                    "directory_hash": "Acko_auto",
                    "client_id": "Acko_auto"
                }
            },
            "covers": {
                "personal_accident": {
                    "cover_id": "personal_accident",
                    "version": 1,
                    "status": "ACTIVE",
                    "tags": [
                        "auto-pilot"
                    ]
                }
            },
            "clauses": {},
            "benefits": {},
            "perils": {},
            "damages": {},
            "created_on": "2026-05-15T08:27:16.699+00:00",
            "updated_on": "2026-05-15T08:27:16.714+00:00"
        },
        {
            "package_id": "private_car_bundled_zero_depreciation_1739437611036",
            "proposal_plan_id": "8672a29b-49cb-418a-a53a-a1d3a4bbd314",
            "sellable_plan_unit_id": "tp_cng_private_car",
            "sellable_plan_unit_version": "1",
            "plan_id": "tp_cng",
            "version": 2,
            "tags": [
                "trial-auto"
            ],
            "parameters": {},
            "covers": {
                "third_party": {
                    "cover_id": "third_party",
                    "version": 1,
                    "status": "ACTIVE",
                    "tags": [
                        "auto-pilot"
                    ]
                }
            },
            "clauses": {},
            "benefits": {},
            "perils": {},
            "damages": {},
            "created_on": "2026-05-15T08:27:16.699+00:00",
            "updated_on": "2026-05-15T08:27:16.714+00:00"
        },
        {
            "package_id": "private_car_bundled_zero_depreciation_1739437611036",
            "proposal_plan_id": "892cd9f4-19cf-4286-a6c8-efc96d83c085",
            "sellable_plan_unit_id": "non_electrical_accessories_private_car",
            "sellable_plan_unit_version": "2",
            "plan_id": "non_electrical_accessories",
            "version": 2,
            "tags": [
                "trial-auto"
            ],
            "parameters": {
                "endorsement_addable": {
                    "plan_parameters_id": "planParameterId-7113a9fe-2b5f-445f-a35c-ec08aaeedb7a",
                    "parameter_version": 1,
                    "id": "endorsement_addable",
                    "status": "ACTIVE",
                    "version": 1,
                    "data_type": "boolean",
                    "uom": "",
                    "value": true,
                    "directory_hash": "Acko_auto",
                    "client_id": "Acko_auto"
                },
                "endorsement_removable": {
                    "plan_parameters_id": "planParameterId-7113a9fe-2b5f-445f-a35c-ec08aaeedb7a",
                    "parameter_version": 1,
                    "id": "endorsement_removable",
                    "status": "ACTIVE",
                    "version": 1,
                    "data_type": "boolean",
                    "uom": "",
                    "value": true,
                    "directory_hash": "Acko_auto",
                    "client_id": "Acko_auto"
                }
            },
            "covers": {
                "own_damage": {
                    "cover_id": "own_damage",
                    "version": 1,
                    "status": "ACTIVE",
                    "tags": [
                        "auto-pilot"
                    ]
                }
            },
            "clauses": {},
            "benefits": {},
            "perils": {},
            "damages": {},
            "created_on": "2026-05-15T08:27:16.699+00:00",
            "updated_on": "2026-05-15T08:27:16.714+00:00"
        },
        {
            "package_id": "private_car_bundled_zero_depreciation_1739437611036",
            "proposal_plan_id": "22cf28ba-305a-4a1a-9e46-a155448255e2",
            "sellable_plan_unit_id": "third_party_private_car",
            "sellable_plan_unit_version": "1",
            "plan_id": "third_party",
            "version": 2,
            "tags": [
                "trial-auto"
            ],
            "parameters": {},
            "covers": {
                "third_party": {
                    "cover_id": "third_party",
                    "version": 1,
                    "status": "ACTIVE",
                    "tags": [
                        "auto-pilot"
                    ]
                }
            },
            "clauses": {},
            "benefits": {},
            "perils": {},
            "damages": {},
            "created_on": "2026-05-15T08:27:16.699+00:00",
            "updated_on": "2026-05-15T08:27:16.714+00:00"
        },
        {
            "package_id": "private_car_bundled_zero_depreciation_1739437611036",
            "proposal_plan_id": "b6694a67-13be-4412-a016-23234864d537",
            "sellable_plan_unit_id": "legal_liability_private_car",
            "sellable_plan_unit_version": "2",
            "plan_id": "legal_liability",
            "version": 2,
            "tags": [
                "trial-auto"
            ],
            "parameters": {
                "endorsement_addable": {
                    "plan_parameters_id": "planParameterId-7e9205de-2235-471e-9b55-ae51e4523ab5",
                    "parameter_version": 1,
                    "id": "endorsement_addable",
                    "status": "ACTIVE",
                    "version": 1,
                    "data_type": "boolean",
                    "uom": "",
                    "value": true,
                    "directory_hash": "Acko_auto",
                    "client_id": "Acko_auto"
                },
                "endorsement_removable": {
                    "plan_parameters_id": "planParameterId-7e9205de-2235-471e-9b55-ae51e4523ab5",
                    "parameter_version": 1,
                    "id": "endorsement_removable",
                    "status": "ACTIVE",
                    "version": 1,
                    "data_type": "boolean",
                    "uom": "",
                    "value": true,
                    "directory_hash": "Acko_auto",
                    "client_id": "Acko_auto"
                }
            },
            "covers": {
                "personal_accident": {
                    "cover_id": "personal_accident",
                    "version": 1,
                    "status": "ACTIVE",
                    "tags": [
                        "auto-pilot"
                    ]
                }
            },
            "clauses": {},
            "benefits": {},
            "perils": {},
            "damages": {},
            "created_on": "2026-05-15T08:27:16.699+00:00",
            "updated_on": "2026-05-15T08:27:16.714+00:00"
        },
        {
            "package_id": "private_car_bundled_zero_depreciation_1739437611036",
            "proposal_plan_id": "bdb044bc-38dc-451c-a6ba-bffe456deebd",
            "sellable_plan_unit_id": "invoice_private_car",
            "sellable_plan_unit_version": "1",
            "plan_id": "invoice",
            "version": 2,
            "tags": [
                "trial-auto"
            ],
            "parameters": {},
            "covers": {
                "own_damage": {
                    "cover_id": "own_damage",
                    "version": 1,
                    "status": "ACTIVE",
                    "tags": [
                        "auto-pilot"
                    ]
                }
            },
            "clauses": {},
            "benefits": {},
            "perils": {},
            "damages": {},
            "created_on": "2026-05-15T08:27:16.699+00:00",
            "updated_on": "2026-05-15T08:27:16.714+00:00"
        }
    ],
    "insured": [
        {
            "parameters": {
                "make_name": {
                    "parameter_version": 1,
                    "value": "Hyundai"
                },
                "make_id": {
                    "parameter_version": 1,
                    "value": 100239
                },
                "registration_year": {
                    "parameter_version": 1,
                    "value": 2026
                },
                "manufacturing_year": {
                    "parameter_version": 1,
                    "value": 2026
                },
                "is_commercial": {
                    "parameter_version": 1,
                    "value": false
                },
                "is_new": {
                    "parameter_version": 1,
                    "value": "false"
                },
                "booking_status": {
                    "parameter_version": 1,
                    "value": "NO"
                },
                "model_name": {
                    "parameter_version": 1,
                    "value": "Creta"
                },
                "model_id": {
                    "parameter_version": 1,
                    "value": 102449
                },
                "fuel_type": {
                    "parameter_version": 1,
                    "value": "petrol"
                },
                "variant_name": {
                    "parameter_version": 1,
                    "value": "S (O) 1.5 Petrol CVT Knight Edition"
                },
                "variant_ekey": {
                    "parameter_version": 1,
                    "value": "99T4RZF1F4RmFr7mE7HhaA"
                },
                "dealership_name": {
                    "parameter_version": 1,
                    "value": "Acko Assured Trident Hyundai (Dealer)"
                },
                "dealership_id": {
                    "parameter_version": 1,
                    "value": 3681
                }
            },
            "insured_id": "d9fa5326-09c3-4935-8134-2974a4dacc71",
            "insured_number": "1",
            "created_on": "2026-05-15T08:27:16.699+00:00",
            "updated_on": "2026-05-15T08:27:16.723+00:00"
        }
    ],
    "users": [
        {
            "role": "proposer",
            "user_id": "535178",
            "parameters": {
                "phone": {
                    "parameter_version": 1,
                    "value": "6000800643"
                },
                "pincode": {
                    "parameter_version": 1,
                    "value": "560038"
                }
            },
            "created_on": "2026-05-15T08:27:16.699+00:00",
            "updated_on": "2026-05-15T08:27:16.708+00:00",
            "deleted": false
        }
    ],
    "orders": [
        {
            "order_id": "1234",
            "proposal_id": "f5c9ba22-881c-45a5-a925-0a488deecc79",
            "header": {
                "schedule_id": 1,
                "payment_plan_id": "01KKTT8N1D6JWFXZ1DF91GKS8B",
                "frequency": "yearly",
                "user": {
                    "role": "proposer",
                    "user_id": "535178",
                    "parameters": {
                        "phone": {
                            "parameter_version": 1,
                            "value": "6000800643"
                        },
                        "pincode": {
                            "parameter_version": 1,
                            "value": "560038"
                        }
                    },
                    "created_on": "2026-03-16T06:25:07.419+00:00",
                    "updated_on": "2026-03-16T06:25:07.419+00:00",
                    "deleted": false
                }
            },
            "plans": [
                {
                    "package_id": "private_car_bundled_zero_depreciation_1739437611036",
                    "proposal_plan_id": "e3dc789b-25a9-49cf-8253-65027b230d50",
                    "sellable_plan_unit_id": "zero_depreciation_private_car",
                    "sellable_plan_unit_version": "1",
                    "plan_id": "zero_depreciation",
                    "created_on": "2026-03-16T06:25:07.419+00:00",
                    "updated_on": "2026-03-16T06:25:07.419+00:00"
                },
                {
                    "package_id": "private_car_bundled_zero_depreciation_1739437611036",
                    "proposal_plan_id": "a000cf2b-f202-4ee7-a741-8b6d5ce528da",
                    "sellable_plan_unit_id": "consumables_private_car",
                    "sellable_plan_unit_version": "1",
                    "plan_id": "consumables",
                    "created_on": "2026-03-16T06:25:07.419+00:00",
                    "updated_on": "2026-03-16T06:25:07.419+00:00"
                },
                {
                    "package_id": "private_car_bundled_zero_depreciation_1739437611036",
                    "proposal_plan_id": "c88edf54-0b47-4c37-a4f1-40f9ff174a56",
                    "sellable_plan_unit_id": "engine_protect_private_car",
                    "sellable_plan_unit_version": "1",
                    "plan_id": "engine_protect",
                    "version": 2,
                    "created_on": "2026-03-16T06:25:07.419+00:00",
                    "updated_on": "2026-03-16T06:25:07.419+00:00"
                },
                {
                    "package_id": "private_car_bundled_zero_depreciation_1739437611036",
                    "proposal_plan_id": "0030c82b-d02b-4037-bcd5-9a1c357616e3",
                    "sellable_plan_unit_id": "electrical_accessories_private_car",
                    "sellable_plan_unit_version": "3",
                    "plan_id": "electrical_accessories",
                    "version": 2,
                    "created_on": "2026-03-16T06:25:07.419+00:00",
                    "updated_on": "2026-03-16T06:25:07.419+00:00"
                },
                {
                    "package_id": "private_car_bundled_zero_depreciation_1739437611036",
                    "proposal_plan_id": "bd9e1887-0af7-4091-81b0-26df8d559e78",
                    "sellable_plan_unit_id": "own_damage_private_car",
                    "sellable_plan_unit_version": "1",
                    "plan_id": "own_damage",
                    "version": 2,
                    "created_on": "2026-03-16T06:25:07.419+00:00",
                    "updated_on": "2026-03-16T06:25:07.419+00:00"
                },
                {
                    "package_id": "private_car_bundled_zero_depreciation_1739437611036",
                    "proposal_plan_id": "b63d6007-3465-46bb-9e05-1987bef61cce",
                    "sellable_plan_unit_id": "pa_unnamed_passenger_private_car",
                    "sellable_plan_unit_version": "2",
                    "plan_id": "pa_unnamed_passenger",
                    "version": 2,
                    "created_on": "2026-03-16T06:25:07.419+00:00",
                    "updated_on": "2026-03-16T06:25:07.419+00:00"
                },
                {
                    "package_id": "private_car_bundled_zero_depreciation_1739437611036",
                    "proposal_plan_id": "8672a29b-49cb-418a-a53a-a1d3a4bbd314",
                    "sellable_plan_unit_id": "tp_cng_private_car",
                    "sellable_plan_unit_version": "1",
                    "plan_id": "tp_cng",
                    "version": 2,
                    "created_on": "2026-03-16T06:25:07.419+00:00",
                    "updated_on": "2026-03-16T06:25:07.419+00:00"
                },
                {
                    "package_id": "private_car_bundled_zero_depreciation_1739437611036",
                    "proposal_plan_id": "892cd9f4-19cf-4286-a6c8-efc96d83c085",
                    "sellable_plan_unit_id": "non_electrical_accessories_private_car",
                    "sellable_plan_unit_version": "2",
                    "plan_id": "non_electrical_accessories",
                    "version": 2,
                    "created_on": "2026-03-16T06:25:07.419+00:00",
                    "updated_on": "2026-03-16T06:25:07.419+00:00"
                },
                {
                    "package_id": "private_car_bundled_zero_depreciation_1739437611036",
                    "proposal_plan_id": "22cf28ba-305a-4a1a-9e46-a155448255e2",
                    "sellable_plan_unit_id": "third_party_private_car",
                    "sellable_plan_unit_version": "1",
                    "plan_id": "third_party",
                    "version": 2,
                    "created_on": "2026-03-16T06:25:07.419+00:00",
                    "updated_on": "2026-03-16T06:25:07.419+00:00"
                },
                {
                    "package_id": "private_car_bundled_zero_depreciation_1739437611036",
                    "proposal_plan_id": "b6694a67-13be-4412-a016-23234864d537",
                    "sellable_plan_unit_id": "legal_liability_private_car",
                    "sellable_plan_unit_version": "2",
                    "plan_id": "legal_liability",
                    "version": 2,
                    "created_on": "2026-03-16T06:25:07.419+00:00",
                    "updated_on": "2026-03-16T06:25:07.419+00:00"
                },
                {
                    "package_id": "private_car_bundled_zero_depreciation_1739437611036",
                    "proposal_plan_id": "bdb044bc-38dc-451c-a6ba-bffe456deebd",
                    "sellable_plan_unit_id": "invoice_private_car",
                    "sellable_plan_unit_version": "1",
                    "plan_id": "invoice",
                    "version": 2,
                    "created_on": "2026-03-16T06:25:07.419+00:00",
                    "updated_on": "2026-03-16T06:25:07.419+00:00"
                }
            ],
            "status": "PAYMENT_SUCCESSFUL",
            "type": "CHARGE",
            "payment_record": {
                "payment_order_id": "mmsw1zmkACVW2YFP1LSW",
                "payment_record_id": "72118776-c612-4ec4-b152-0ea2fae14756",
                "transaction_date": "2026-03-16T07:55:35.354449Z",
                "payment_status": "PAYMENT_SUCCESSFUL",
                "gross_amount": 12383.66,
                "net_amount": 12383.66,
                "tax_amount": 0,
                "payment_type": "manual",
                "payment_mode": "Online"
            },
            "version": 4,
            "version_history": [],
            "instalment_details": {
                "total_amount": 12383.66,
                "paid_amount": 12383.66,
                "due_amount": 0.0,
                "total_net_amount": 12383.66,
                "paid_net_amount": 12383.66,
                "due_net_amount": 0.0,
                "total_tax_amount": 0,
                "paid_tax_amount": 0,
                "due_tax_amount": 0,
                "start_date": "2026-03-16T00:00:00Z",
                "end_date": "2027-03-15T23:59:59Z",
                "tax_breakups": [
                    {
                        "tax_type": "tax",
                        "tax_amount": 0
                    }
                ]
            },
            "instalments": [
                {
                    "instalment_id": 1,
                    "net_amount": 12383.66,
                    "tax_amount": 0,
                    "gross_amount": 12383.66,
                    "tax_breakups": [
                        {
                            "tax_type": "tax",
                            "tax_amount": 0
                        }
                    ],
                    "collected_amount": 12383.66,
                    "status": "processed",
                    "schedule_date": "2026-03-16T00:00:00Z",
                    "transaction_date": "2026-03-16T07:55:35.354449Z",
                    "payment_order_ids": [
                        "mmsw1zmkACVW2YFP1LSW"
                    ],
                    "auto_debit": false,
                    "type": "periodic",
                    "invoice_number": "INV0000000004800"
                }
            ],
            "created_on": "2026-05-15T08:27:16.699+00:00",
            "updated_on": "2026-05-15T08:27:16.699+00:00"
        }
    ],
    "premium": {
        "premium_details": {
            "plan_details": [
                {
                    "plan_id": "car_bundled",
                    "gross_premium": 550,
                    "premium_attributes": {
                        "net_premium": 550,
                        "discount": 0,
                        "tax": 0,
                        "loading": 0
                    },
                    "insured_details": [
                        {
                            "id": "miee4pjtduhlf2g2q1",
                            "gross_premium": 550,
                            "premium_attributes": {
                                "net_premium": 550,
                                "discount": 0,
                                "tax": 0,
                                "loading": 0
                            },
                            "additional_details": [
                                {
                                    "id": "tp_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "cover"
                                },
                                {
                                    "id": "own_damage_basic_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "cover"
                                },
                                {
                                    "id": "pa_owner_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "engine_protect_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "invoice_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "pa_unnamed_passenger_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "rsa_outstation_keyprotect_combo_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "legal_liability_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "electrical_accessories_own_damage_basic_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "non_electrical_accessories_own_damage_basic_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "consumables_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                }
                            ],
                            "parameters": {
                                "variant_id": "12323",
                                "age": "2",
                                "registration_number": "GJ06PN5933",
                                "ex_showroom_price": 100000,
                                "vehicle_type": "private"
                            }
                        }
                    ]
                },
                {
                    "plan_id": "car_bundled_with_zd",
                    "gross_premium": 550,
                    "premium_attributes": {
                        "net_premium": 550,
                        "discount": 0,
                        "tax": 0,
                        "loading": 0
                    },
                    "insured_details": [
                        {
                            "id": "miee4pjtduhlf2g2q1",
                            "gross_premium": 550,
                            "premium_attributes": {
                                "net_premium": 550,
                                "discount": 0,
                                "tax": 0,
                                "loading": 0
                            },
                            "additional_details": [
                                {
                                    "id": "tp_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "cover"
                                },
                                {
                                    "id": "own_damage_basic_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "cover"
                                },
                                {
                                    "id": "zero_depreciation_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "cover"
                                },
                                {
                                    "id": "pa_owner_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "engine_protect_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "invoice_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "pa_unnamed_passenger_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "rsa_outstation_keyprotect_combo_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "legal_liability_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "electrical_accessories_own_damage_basic_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "non_electrical_accessories_own_damage_basic_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "consumables_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                }
                            ],
                            "parameters": {
                                "variant_id": "12323",
                                "age": "2",
                                "registration_number": "GJ06PN5933",
                                "ex_showroom_price": 100000,
                                "vehicle_type": "private"
                            }
                        }
                    ]
                },
                {
                    "plan_id": "car_bundled_three_plus_three",
                    "gross_premium": 550,
                    "premium_attributes": {
                        "net_premium": 550,
                        "discount": 0,
                        "tax": 0,
                        "loading": 0
                    },
                    "insured_details": [
                        {
                            "id": "miee4pjtduhlf2g2q1",
                            "gross_premium": 550,
                            "premium_attributes": {
                                "net_premium": 550,
                                "discount": 0,
                                "tax": 0,
                                "loading": 0
                            },
                            "additional_details": [
                                {
                                    "id": "tp_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "cover"
                                },
                                {
                                    "id": "own_damage_basic_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "cover"
                                },
                                {
                                    "id": "pa_owner_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "engine_protect_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "invoice_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "pa_unnamed_passenger_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "rsa_outstation_keyprotect_combo_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "legal_liability_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "electrical_accessories_own_damage_basic_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "non_electrical_accessories_own_damage_basic_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "consumables_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                }
                            ],
                            "parameters": {
                                "variant_id": "12323",
                                "age": "2",
                                "registration_number": "GJ06PN5933",
                                "ex_showroom_price": 100000,
                                "vehicle_type": "private"
                            }
                        }
                    ]
                },
                {
                    "plan_id": "car_bundled_with_zd_three_plus_three",
                    "gross_premium": 550,
                    "premium_attributes": {
                        "net_premium": 550,
                        "discount": 0,
                        "tax": 0,
                        "loading": 0
                    },
                    "insured_details": [
                        {
                            "id": "miee4pjtduhlf2g2q1",
                            "gross_premium": 550,
                            "premium_attributes": {
                                "net_premium": 550,
                                "discount": 0,
                                "tax": 0,
                                "loading": 0
                            },
                            "additional_details": [
                                {
                                    "id": "tp_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "cover"
                                },
                                {
                                    "id": "own_damage_basic_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "cover"
                                },
                                {
                                    "id": "zero_depreciation_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "cover"
                                },
                                {
                                    "id": "pa_owner_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "engine_protect_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "invoice_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "pa_unnamed_passenger_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "rsa_outstation_keyprotect_combo_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "legal_liability_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "electrical_accessories_own_damage_basic_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "non_electrical_accessories_own_damage_basic_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                },
                                {
                                    "id": "consumables_car",
                                    "detail": [
                                        {
                                            "id": "net_premium",
                                            "value": 550,
                                            "formula": "(1-ncb)*idv",
                                            "calculation_order": 1,
                                            "version": 86,
                                            "amount": 550,
                                            "detail": [
                                                {
                                                    "id": "ncb",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "idv",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "discount",
                                            "value": 0,
                                            "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                            "calculation_order": 3,
                                            "version": 11,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "od_factor",
                                                    "value": 0.4,
                                                    "formula": "value",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "coupon_factor",
                                                    "value": 0.1,
                                                    "formula": "value",
                                                    "amount": 0
                                                }
                                            ]
                                        },
                                        {
                                            "id": "tax",
                                            "value": 0,
                                            "formula": "cgst+sgst",
                                            "calculation_order": 4,
                                            "version": 17,
                                            "amount": 0,
                                            "detail": [
                                                {
                                                    "id": "cgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                },
                                                {
                                                    "id": "sgst",
                                                    "value": 0,
                                                    "formula": "((net_premium-discount)*(value/100))",
                                                    "amount": 0
                                                }
                                            ]
                                        }
                                    ],
                                    "formula": "(net_premium-discount+tax)",
                                    "amount": 550,
                                    "type": "addon"
                                }
                            ],
                            "parameters": {
                                "variant_id": "12323",
                                "age": "2",
                                "registration_number": "GJ06PN5933",
                                "ex_showroom_price": 100000,
                                "vehicle_type": "private"
                            }
                        }
                    ]
                }
            ],
            "gross_premium": 17758.893822609225,
            "premium_attributes": {
                "net_premium": 17758.893822609225,
                "discount": 0,
                "tax": 0,
                "loading": 0
            }
        },
        "created_on": "2026-05-15T08:27:16.699+00:00",
        "updated_on": "2026-05-15T08:27:16.699+00:00"
    },
    "quotes": [
        {
            "quote_id": "cb01767b-20dd-4d05-956a-4fdaabb7060b",
            "status": "created",
            "quote_data": {
                "factor": 1,
                "installment_factor": [
                    1
                ],
                "quote_parameter": {
                    "frequency": "lump-sum",
                    "product": "car",
                    "lob": "auto"
                },
                "meta_data": {
                    "discount_rule_parameters": {
                        "eligibility_rules": {
                            "rule_id": "retail_discount_eligibility",
                            "version": 49
                        },
                        "discount_rules": {
                            "rule_id": "discount_response_builder",
                            "version": 11
                        },
                        "eligibility_parameters": {
                            "default_discount": "AUTO_COUPON",
                            "discount_code": "AUTO_COUPON",
                            "is_gmc_customer": true,
                            "is_health_customer": false
                        }
                    },
                    "premium_rule_parameters": {
                        "invoke_order_rules": {
                            "rule_id": "invoke_order_rule_nldt",
                            "version": 32
                        },
                        "premium_formula_rules": {
                            "rule_id": "premium_formula_rule_nldt",
                            "version": 27
                        }
                    },
                    "pricing_rule_parameters": {
                        "pricing_rules": {
                            "rule_id": "sureos_retail_pricing_grid",
                            "version": 86
                        }
                    },
                    "quote_rule_parameters": {
                        "quote_rules": {
                            "rule_id": "evaluate_quote_factor",
                            "version": 5
                        }
                    },
                    "taxation_rule_parameters": {
                        "data": {
                            "address": {
                                "billing_address": {
                                    "state_code": "KA"
                                },
                                "sold_by": {
                                    "state_code": "KA"
                                }
                            }
                        },
                        "taxation_rules": {
                            "rule_id": "tax_response_builder",
                            "version": 17
                        }
                    }
                },
                "premium_detail": {
                    "plan_details": [
                        {
                            "plan_id": "car_bundled",
                            "gross_premium": 550,
                            "premium_attributes": {
                                "net_premium": 550,
                                "discount": 0,
                                "tax": 0,
                                "loading": 0
                            },
                            "insured_details": [
                                {
                                    "id": "miee4pjtduhlf2g2q1",
                                    "gross_premium": 550,
                                    "premium_attributes": {
                                        "net_premium": 550,
                                        "discount": 0,
                                        "tax": 0,
                                        "loading": 0
                                    },
                                    "additional_details": [
                                        {
                                            "id": "tp_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "cover"
                                        },
                                        {
                                            "id": "own_damage_basic_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "cover"
                                        },
                                        {
                                            "id": "pa_owner_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "engine_protect_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "invoice_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "pa_unnamed_passenger_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "rsa_outstation_keyprotect_combo_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "legal_liability_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "electrical_accessories_own_damage_basic_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "non_electrical_accessories_own_damage_basic_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "consumables_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        }
                                    ],
                                    "parameters": {
                                        "variant_id": "12323",
                                        "age": "2",
                                        "registration_number": "GJ06PN5933",
                                        "ex_showroom_price": 100000,
                                        "vehicle_type": "private"
                                    }
                                }
                            ]
                        },
                        {
                            "plan_id": "car_bundled_with_zd",
                            "gross_premium": 550,
                            "premium_attributes": {
                                "net_premium": 550,
                                "discount": 0,
                                "tax": 0,
                                "loading": 0
                            },
                            "insured_details": [
                                {
                                    "id": "miee4pjtduhlf2g2q1",
                                    "gross_premium": 550,
                                    "premium_attributes": {
                                        "net_premium": 550,
                                        "discount": 0,
                                        "tax": 0,
                                        "loading": 0
                                    },
                                    "additional_details": [
                                        {
                                            "id": "tp_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "cover"
                                        },
                                        {
                                            "id": "own_damage_basic_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "cover"
                                        },
                                        {
                                            "id": "zero_depreciation_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "cover"
                                        },
                                        {
                                            "id": "pa_owner_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "engine_protect_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "invoice_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "pa_unnamed_passenger_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "rsa_outstation_keyprotect_combo_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "legal_liability_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "electrical_accessories_own_damage_basic_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "non_electrical_accessories_own_damage_basic_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "consumables_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        }
                                    ],
                                    "parameters": {
                                        "variant_id": "12323",
                                        "age": "2",
                                        "registration_number": "GJ06PN5933",
                                        "ex_showroom_price": 100000,
                                        "vehicle_type": "private"
                                    }
                                }
                            ]
                        },
                        {
                            "plan_id": "car_bundled_three_plus_three",
                            "gross_premium": 550,
                            "premium_attributes": {
                                "net_premium": 550,
                                "discount": 0,
                                "tax": 0,
                                "loading": 0
                            },
                            "insured_details": [
                                {
                                    "id": "miee4pjtduhlf2g2q1",
                                    "gross_premium": 550,
                                    "premium_attributes": {
                                        "net_premium": 550,
                                        "discount": 0,
                                        "tax": 0,
                                        "loading": 0
                                    },
                                    "additional_details": [
                                        {
                                            "id": "tp_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "cover"
                                        },
                                        {
                                            "id": "own_damage_basic_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "cover"
                                        },
                                        {
                                            "id": "pa_owner_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "engine_protect_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "invoice_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "pa_unnamed_passenger_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "rsa_outstation_keyprotect_combo_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "legal_liability_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "electrical_accessories_own_damage_basic_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "non_electrical_accessories_own_damage_basic_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "consumables_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        }
                                    ],
                                    "parameters": {
                                        "variant_id": "12323",
                                        "age": "2",
                                        "registration_number": "GJ06PN5933",
                                        "ex_showroom_price": 100000,
                                        "vehicle_type": "private"
                                    }
                                }
                            ]
                        },
                        {
                            "plan_id": "car_bundled_with_zd_three_plus_three",
                            "gross_premium": 550,
                            "premium_attributes": {
                                "net_premium": 550,
                                "discount": 0,
                                "tax": 0,
                                "loading": 0
                            },
                            "insured_details": [
                                {
                                    "id": "miee4pjtduhlf2g2q1",
                                    "gross_premium": 550,
                                    "premium_attributes": {
                                        "net_premium": 550,
                                        "discount": 0,
                                        "tax": 0,
                                        "loading": 0
                                    },
                                    "additional_details": [
                                        {
                                            "id": "tp_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "cover"
                                        },
                                        {
                                            "id": "own_damage_basic_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "cover"
                                        },
                                        {
                                            "id": "zero_depreciation_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "cover"
                                        },
                                        {
                                            "id": "pa_owner_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "engine_protect_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "invoice_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "pa_unnamed_passenger_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "rsa_outstation_keyprotect_combo_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "legal_liability_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "electrical_accessories_own_damage_basic_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "non_electrical_accessories_own_damage_basic_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        },
                                        {
                                            "id": "consumables_car",
                                            "detail": [
                                                {
                                                    "id": "net_premium",
                                                    "value": 550,
                                                    "formula": "(1-ncb)*idv",
                                                    "calculation_order": 1,
                                                    "version": 86,
                                                    "amount": 550,
                                                    "detail": [
                                                        {
                                                            "id": "ncb",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "idv",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "discount",
                                                    "value": 0,
                                                    "formula": "net_premium * max(0.92,(od_factor+coupon_factor))",
                                                    "calculation_order": 3,
                                                    "version": 11,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "od_factor",
                                                            "value": 0.4,
                                                            "formula": "value",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "coupon_factor",
                                                            "value": 0.1,
                                                            "formula": "value",
                                                            "amount": 0
                                                        }
                                                    ]
                                                },
                                                {
                                                    "id": "tax",
                                                    "value": 0,
                                                    "formula": "cgst+sgst",
                                                    "calculation_order": 4,
                                                    "version": 17,
                                                    "amount": 0,
                                                    "detail": [
                                                        {
                                                            "id": "cgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        },
                                                        {
                                                            "id": "sgst",
                                                            "value": 0,
                                                            "formula": "((net_premium-discount)*(value/100))",
                                                            "amount": 0
                                                        }
                                                    ]
                                                }
                                            ],
                                            "formula": "(net_premium-discount+tax)",
                                            "amount": 550,
                                            "type": "addon"
                                        }
                                    ],
                                    "parameters": {
                                        "variant_id": "12323",
                                        "age": "2",
                                        "registration_number": "GJ06PN5933",
                                        "ex_showroom_price": 100000,
                                        "vehicle_type": "private"
                                    }
                                }
                            ]
                        }
                    ],
                    "gross_premium": 17758.893822609225,
                    "premium_attributes": {
                        "net_premium": 17758.893822609225,
                        "discount": 0,
                        "tax": 0,
                        "loading": 0
                    }
                }
            },
            "created_on": "2026-05-15T08:27:16.699+00:00",
            "updated_on": "2026-05-15T08:27:16.744+00:00"
        }
    ],
    "endorsements": []
}'

get-proposal api
curl --location 'https://health-proposal-service-migration-uat.internal.ackodev.com/acko/v1/proposal/f5c9ba22-881c-45a5-a925-0a488deecc79' \
--header 'directory-location: /acko/health/Health_uat' \
--header 'X-Client: auto' \
--header 'Cookie: <COOKIE_HEADER_REDACTED>' \
--data ''

if there is already some existing apis written in sureos client, then use them instead of defining again, if not present then prompt the user to provide the end point

Workflow executor create_policy_auto_buy process:
- Accept proposal_id plus post-payment proposal update fields in the workflow request payload.
- In config_new_car_sdui.json, create_policy_auto_buy should normalize the request, call Proposal service GET /acko/v1/proposal/{proposal_id} directly so the existing proposal stays in raw SureOS shape, patch normalized request data into that raw proposal with autoBuyProposalPatchExecutor, update Proposal service, then pass the updated raw proposal response into policy-service POST /api/v2/policy/create.
- Do not call update_proposal_auto_buy from create_policy_auto_buy because that subprocess runs proposal_state_validation.
- Do not call get_proposal_auto_buy from create_policy_auto_buy because that subprocess converts the raw SureOS proposal into auto/MO shape and can drop raw sections such as orders.
- Reuse bffInputNormalizer and autoBuyProposalPatchExecutor in create_policy_auto_buy, but do not run enrich_data or proposal_state_validation in this flow.
- For auto buy proposal patching, accept policy_start_date in the request as an ISO offset string such as 2026-05-19T00:00:00+05:30 and persist it unchanged through ProposalContractMapper into header.parameters.policy_start_date.value.
- Keep config_new_car_old_sdui.json unchanged as the two-node fallback with only get_proposal and create_policy.
- Pass the updated proposal returned by Proposal service PUT into policy-service POST /api/v2/policy/create.
- Do not pass the original workflow input directly to create-policy.
- For local workflow-executer-service testing, keep application-local.yaml limited to local overrides and set acko.policy-service.url to http://localhost:5010. Run with dev,local profiles when dev UAT dependencies are still needed.
