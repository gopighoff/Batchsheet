"! <p class="shorttext synchronized">Consumption model for client proxy - generated</p>
"! This class has been generated based on the metadata with namespace
"! <em>com.sap.gateway.srvd_a2x.api_product_availy_info.v0001</em>
CLASS zsm_materialavail DEFINITION
  PUBLIC
  INHERITING FROM /iwbep/cl_v4_abs_pm_model_prov
  CREATE PUBLIC.

  PUBLIC SECTION.

    TYPES:
      "! <p class="shorttext synchronized">Types for "OData Primitive Types"</p>
      BEGIN OF tys_types_for_prim_types,
        "! Used for primitive type ATPCHECKING_RULE
        atpchecking_rule           TYPE c LENGTH 2,
        "! Used for primitive type ATPCHECKING_RULE_10
        atpchecking_rule_10        TYPE c LENGTH 2,
        "! Used for primitive type ATPCHECKING_RULE_11
        atpchecking_rule_11        TYPE c LENGTH 2,
        "! Used for primitive type ATPCHECKING_RULE_2
        atpchecking_rule_2         TYPE c LENGTH 2,
        "! Used for primitive type ATPCHECKING_RULE_3
        atpchecking_rule_3         TYPE c LENGTH 2,
        "! Used for primitive type ATPCHECKING_RULE_4
        atpchecking_rule_4         TYPE c LENGTH 2,
        "! Used for primitive type ATPCHECKING_RULE_5
        atpchecking_rule_5         TYPE c LENGTH 2,
        "! Used for primitive type ATPCHECKING_RULE_6
        atpchecking_rule_6         TYPE c LENGTH 2,
        "! Used for primitive type ATPCHECKING_RULE_7
        atpchecking_rule_7         TYPE c LENGTH 2,
        "! Used for primitive type ATPCHECKING_RULE_8
        atpchecking_rule_8         TYPE c LENGTH 2,
        "! Used for primitive type ATPCHECKING_RULE_9
        atpchecking_rule_9         TYPE c LENGTH 2,
        "! Used for primitive type AVAILABLE_QUANTITY_IN_BASE
        available_quantity_in_base TYPE p LENGTH 8 DECIMALS 3,
        "! Used for primitive type AVAILABLE_QUANTITY_IN_BA_2
        available_quantity_in_ba_2 TYPE p LENGTH 8 DECIMALS 3,
        "! Used for primitive type AVAILABLE_QUANTITY_IN_BA_3
        available_quantity_in_ba_3 TYPE p LENGTH 8 DECIMALS 3,
        "! Used for primitive type BASE_UNIT
        base_unit                  TYPE c LENGTH 3,
        "! Used for primitive type BASE_UNIT_2
        base_unit_2                TYPE c LENGTH 3,
        "! Used for primitive type BASE_UNIT_3
        base_unit_3                TYPE c LENGTH 3,
        "! Used for primitive type PRODUCT_AVAILABILITY_UTCDA
        product_availability_utcda TYPE timestamp,
        "! Used for primitive type PRODUCT_AVAILABILITY_UTC_2
        product_availability_utc_2 TYPE timestamp,
        "! Used for primitive type PRODUCT_AVAILABILITY_UTC_3
        product_availability_utc_3 TYPE timestamp,
      END OF tys_types_for_prim_types.

    TYPES:
      "! <p class="shorttext synchronized">Types for primitive collection fields</p>
      BEGIN OF tys_types_for_prim_colls,
        "! additionalTargets
        "! Used for TYS_SAP_MESSAGE-ADDITIONAL_TARGETS
        additional_targets TYPE string,
      END OF tys_types_for_prim_colls.

    TYPES:
      "! <p class="shorttext synchronized">D_AvailyDetmAvailyAtDteTmeR</p>
      BEGIN OF tys_d_availy_detm_availy_at_dt,
        "! AvailableQuantityInBaseUnit
        available_quantity_in_base TYPE p LENGTH 8 DECIMALS 3,
        "! BaseUnit
        base_unit                  TYPE c LENGTH 3,
        "! BaseUnitISOCode
        base_unit_isocode          TYPE c LENGTH 3,
      END OF tys_d_availy_detm_availy_at_dt,
      "! <p class="shorttext synchronized">List of D_AvailyDetmAvailyAtDteTmeR</p>
      tyt_d_availy_detm_availy_at_dt TYPE STANDARD TABLE OF tys_d_availy_detm_availy_at_dt WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">Value Control Structure of D_AVAILY_DETM_AVAILY_OF_QT</p>
      BEGIN OF tys_value_controls_1,
        "! PRODUCT_AVAILABILITY_UTCDA
        product_availability_utcda TYPE /iwbep/v4_value_control,
      END OF tys_value_controls_1.

    TYPES:
      "! <p class="shorttext synchronized">D_AvailyDetmAvailyOfQtyR</p>
      BEGIN OF tys_d_availy_detm_availy_of_qt,
        "! <em>Value Control Structure</em>
        value_controls             TYPE tys_value_controls_1,
        "! ProdAvailyIANATimeZone
        prod_availy_ianatime_zone  TYPE c LENGTH 64,
        "! ProdAvailyTmeZnIANACode
        prod_availy_tme_zn_ianacod TYPE c LENGTH 4,
        "! ProductAvailabilityTimeZone
        product_availability_time  TYPE c LENGTH 6,
        "! ProductAvailabilityUTCDateTime
        product_availability_utcda TYPE timestamp,
      END OF tys_d_availy_detm_availy_of_qt,
      "! <p class="shorttext synchronized">List of D_AvailyDetmAvailyOfQtyR</p>
      tyt_d_availy_detm_availy_of_qt TYPE STANDARD TABLE OF tys_d_availy_detm_availy_of_qt WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">Value Control Structure of D_AVAILY_DETM_AVAILY_TME_S</p>
      BEGIN OF tys_value_controls_2,
        "! PROD_AVAILY_PERD_END_UTCDT
        prod_availy_perd_end_utcdt TYPE /iwbep/v4_value_control,
        "! PROD_AVAILY_PERD_STRT_UTCD
        prod_availy_perd_strt_utcd TYPE /iwbep/v4_value_control,
      END OF tys_value_controls_2.

    TYPES:
      "! <p class="shorttext synchronized">D_AvailyDetmAvailyTmeSersR</p>
      BEGIN OF tys_d_availy_detm_availy_tme_s,
        "! <em>Value Control Structure</em>
        value_controls             TYPE tys_value_controls_2,
        "! AvailableQuantityInBaseUnit
        available_quantity_in_base TYPE p LENGTH 8 DECIMALS 3,
        "! BaseUnit
        base_unit                  TYPE c LENGTH 3,
        "! BaseUnitISOCode
        base_unit_isocode          TYPE c LENGTH 3,
        "! ProdAvailyPerdEndIANATmzn
        prod_availy_perd_end_ianat TYPE c LENGTH 64,
        "! ProdAvailyPerdEndTimeZone
        prod_availy_perd_end_time  TYPE c LENGTH 6,
        "! ProdAvailyPerdEndTmznIANACode
        prod_availy_perd_end_tmzn  TYPE c LENGTH 4,
        "! ProdAvailyPerdEndUTCDteTme
        prod_availy_perd_end_utcdt TYPE timestamp,
        "! ProdAvailyPerdStrtIANATmzn
        prod_availy_perd_strt_iana TYPE c LENGTH 64,
        "! ProdAvailyPerdStrtTimeZone
        prod_availy_perd_strt_time TYPE c LENGTH 6,
        "! ProdAvailyPerdStrtTmznIANACode
        prod_availy_perd_strt_tmzn TYPE c LENGTH 4,
        "! ProdAvailyPerdStrtUTCDteTme
        prod_availy_perd_strt_utcd TYPE timestamp,
      END OF tys_d_availy_detm_availy_tme_s,
      "! <p class="shorttext synchronized">List of D_AvailyDetmAvailyTmeSersR</p>
      tyt_d_availy_detm_availy_tme_s TYPE STANDARD TABLE OF tys_d_availy_detm_availy_tme_s WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">D_DetmAvailyCharcValueP</p>
      BEGIN OF tys_d_detm_availy_charc_value,
        "! CharcCatalogCharacteristicName
        charc_catalog_characterist TYPE c LENGTH 70,
        "! CharcCatalogCharcValue
        charc_catalog_charc_value  TYPE c LENGTH 40,
      END OF tys_d_detm_availy_charc_value,
      "! <p class="shorttext synchronized">List of D_DetmAvailyCharcValueP</p>
      tyt_d_detm_availy_charc_value TYPE STANDARD TABLE OF tys_d_detm_availy_charc_value WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">D_DetmAvailyDocAttributeP</p>
      BEGIN OF tys_d_detm_availy_doc_attribut,
        "! ATPRelevantDocumentPurpose
        atprelevant_document_purpo TYPE c LENGTH 4,
        "! _Characteristics
        characteristics            TYPE tyt_d_detm_availy_charc_value,
      END OF tys_d_detm_availy_doc_attribut,
      "! <p class="shorttext synchronized">List of D_DetmAvailyDocAttributeP</p>
      tyt_d_detm_availy_doc_attribut TYPE STANDARD TABLE OF tys_d_detm_availy_doc_attribut WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">Value Control Structure of SAP_MESSAGE</p>
      BEGIN OF tys_value_controls_3,
        "! TARGET
        target       TYPE /iwbep/v4_value_control,
        "! LONGTEXT_URL
        longtext_url TYPE /iwbep/v4_value_control,
      END OF tys_value_controls_3.

    TYPES:
      "! <p class="shorttext synchronized">SAP__Message</p>
      BEGIN OF tys_sap_message,
        "! <em>Value Control Structure</em>
        value_controls     TYPE tys_value_controls_3,
        "! code
        code               TYPE string,
        "! message
        message            TYPE string,
        "! target
        target             TYPE string,
        "! additionalTargets
        additional_targets TYPE STANDARD TABLE OF tys_types_for_prim_colls-additional_targets WITH DEFAULT KEY,
        "! transition
        transition         TYPE abap_bool,
        "! numericSeverity
        numeric_severity   TYPE int1,
        "! longtextUrl
        longtext_url       TYPE string,
      END OF tys_sap_message,
      "! <p class="shorttext synchronized">List of SAP__Message</p>
      tyt_sap_message TYPE STANDARD TABLE OF tys_sap_message WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">Value Control Structure</p>
      BEGIN OF tys_value_controls_4,
        "! PRODUCT_AVAILABILITY_UTCDA
        product_availability_utcda TYPE /iwbep/v4_value_control,
      END OF tys_value_controls_4.

    TYPES:
      "! <p class="shorttext synchronized">Value Control Structure</p>
      BEGIN OF tys_value_controls_5,
        "! PRODUCT_AVAILABILITY_UTCDA
        product_availability_utcda TYPE /iwbep/v4_value_control,
      END OF tys_value_controls_5.

    TYPES:
      "! <p class="shorttext synchronized">Value Control Structure</p>
      BEGIN OF tys_value_controls_6,
        "! PRODUCT_AVAILABILITY_UTCDA
        product_availability_utcda TYPE /iwbep/v4_value_control,
      END OF tys_value_controls_6.

    TYPES:
      "! <p class="shorttext synchronized">Parameters of action DetermineAvailabilityAtDateTme</p>
      "! <em>with the internal name</em> DETERMINE_AVAILABILITY_AT
      BEGIN OF tys_parameters_1,
        "! ATPCheckingRule
        atpchecking_rule           TYPE c LENGTH 2,
        "! ProductAvailabilityUTCDateTime
        product_availability_utcda TYPE timestamp,
        "! _DocumentAttributes
        document_attributes        TYPE tys_d_detm_availy_doc_attribut,
        "! <em>Value Control Structure</em>
        value_controls             TYPE tys_value_controls_4,
      END OF tys_parameters_1,
      "! <p class="shorttext synchronized">List of TYS_PARAMETERS_1</p>
      tyt_parameters_1 TYPE STANDARD TABLE OF tys_parameters_1 WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">Parameters of action DetmAvailabilityTimeSeries</p>
      "! <em>with the internal name</em> DETM_AVAILABILITY_TIME_S_4
      BEGIN OF tys_parameters_2,
        "! ATPCheckingRule
        atpchecking_rule    TYPE c LENGTH 2,
        "! _DocumentAttributes
        document_attributes TYPE tys_d_detm_availy_doc_attribut,
      END OF tys_parameters_2,
      "! <p class="shorttext synchronized">List of TYS_PARAMETERS_2</p>
      tyt_parameters_2 TYPE STANDARD TABLE OF tys_parameters_2 WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">Parameters of action DetmAvailabilityTimeSeries</p>
      "! <em>with the internal name</em> DETM_AVAILABILITY_TIME_S_5
      BEGIN OF tys_parameters_3,
        "! ATPCheckingRule
        atpchecking_rule    TYPE c LENGTH 2,
        "! _DocumentAttributes
        document_attributes TYPE tys_d_detm_availy_doc_attribut,
      END OF tys_parameters_3,
      "! <p class="shorttext synchronized">List of TYS_PARAMETERS_3</p>
      tyt_parameters_3 TYPE STANDARD TABLE OF tys_parameters_3 WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">Parameters of action DetermineAvailabilityAtDateTme</p>
      "! <em>with the internal name</em> DETERMINE_AVAILABILITY_A_2
      BEGIN OF tys_parameters_4,
        "! ATPCheckingRule
        atpchecking_rule           TYPE c LENGTH 2,
        "! ProductAvailabilityUTCDateTime
        product_availability_utcda TYPE timestamp,
        "! _DocumentAttributes
        document_attributes        TYPE tys_d_detm_availy_doc_attribut,
        "! <em>Value Control Structure</em>
        value_controls             TYPE tys_value_controls_5,
      END OF tys_parameters_4,
      "! <p class="shorttext synchronized">List of TYS_PARAMETERS_4</p>
      tyt_parameters_4 TYPE STANDARD TABLE OF tys_parameters_4 WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">Parameters of action DetermineAvailabilityAtDateTme</p>
      "! <em>with the internal name</em> DETERMINE_AVAILABILITY_A_3
      BEGIN OF tys_parameters_5,
        "! ATPCheckingRule
        atpchecking_rule           TYPE c LENGTH 2,
        "! ProductAvailabilityUTCDateTime
        product_availability_utcda TYPE timestamp,
        "! _DocumentAttributes
        document_attributes        TYPE tys_d_detm_availy_doc_attribut,
        "! <em>Value Control Structure</em>
        value_controls             TYPE tys_value_controls_6,
      END OF tys_parameters_5,
      "! <p class="shorttext synchronized">List of TYS_PARAMETERS_5</p>
      tyt_parameters_5 TYPE STANDARD TABLE OF tys_parameters_5 WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">Parameters of action DetermineAvailabilityOfQty</p>
      "! <em>with the internal name</em> DETERMINE_AVAILABILITY_OF
      BEGIN OF tys_parameters_6,
        "! ATPCheckingRule
        atpchecking_rule           TYPE c LENGTH 2,
        "! AvailableQuantityInBaseUnit
        available_quantity_in_base TYPE p LENGTH 8 DECIMALS 3,
        "! BaseUnit
        base_unit                  TYPE c LENGTH 3,
        "! _DocumentAttributes
        document_attributes        TYPE tys_d_detm_availy_doc_attribut,
      END OF tys_parameters_6,
      "! <p class="shorttext synchronized">List of TYS_PARAMETERS_6</p>
      tyt_parameters_6 TYPE STANDARD TABLE OF tys_parameters_6 WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">Parameters of action DetermineAvailabilityOfQty</p>
      "! <em>with the internal name</em> DETERMINE_AVAILABILITY_O_2
      BEGIN OF tys_parameters_7,
        "! ATPCheckingRule
        atpchecking_rule           TYPE c LENGTH 2,
        "! AvailableQuantityInBaseUnit
        available_quantity_in_base TYPE p LENGTH 8 DECIMALS 3,
        "! BaseUnit
        base_unit                  TYPE c LENGTH 3,
        "! _DocumentAttributes
        document_attributes        TYPE tys_d_detm_availy_doc_attribut,
      END OF tys_parameters_7,
      "! <p class="shorttext synchronized">List of TYS_PARAMETERS_7</p>
      tyt_parameters_7 TYPE STANDARD TABLE OF tys_parameters_7 WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">Parameters of action DetermineAvailabilityOfQty</p>
      "! <em>with the internal name</em> DETERMINE_AVAILABILITY_O_3
      BEGIN OF tys_parameters_8,
        "! ATPCheckingRule
        atpchecking_rule           TYPE c LENGTH 2,
        "! AvailableQuantityInBaseUnit
        available_quantity_in_base TYPE p LENGTH 8 DECIMALS 3,
        "! BaseUnit
        base_unit                  TYPE c LENGTH 3,
        "! _DocumentAttributes
        document_attributes        TYPE tys_d_detm_availy_doc_attribut,
      END OF tys_parameters_8,
      "! <p class="shorttext synchronized">List of TYS_PARAMETERS_8</p>
      tyt_parameters_8 TYPE STANDARD TABLE OF tys_parameters_8 WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">Parameters of action DetmAvailabilityTimeSeries</p>
      "! <em>with the internal name</em> DETM_AVAILABILITY_TIME_SER
      BEGIN OF tys_parameters_9,
        "! ATPCheckingRule
        atpchecking_rule    TYPE c LENGTH 2,
        "! _DocumentAttributes
        document_attributes TYPE tys_d_detm_availy_doc_attribut,
      END OF tys_parameters_9,
      "! <p class="shorttext synchronized">List of TYS_PARAMETERS_9</p>
      tyt_parameters_9 TYPE STANDARD TABLE OF tys_parameters_9 WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">Parameters of action DetmAvailabilityTimeSeries</p>
      "! <em>with the internal name</em> DETM_AVAILABILITY_TIME_S_2
      BEGIN OF tys_parameters_10,
        "! ATPCheckingRule
        atpchecking_rule    TYPE c LENGTH 2,
        "! _DocumentAttributes
        document_attributes TYPE tys_d_detm_availy_doc_attribut,
      END OF tys_parameters_10,
      "! <p class="shorttext synchronized">List of TYS_PARAMETERS_10</p>
      tyt_parameters_10 TYPE STANDARD TABLE OF tys_parameters_10 WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">Parameters of action DetmAvailabilityTimeSeries</p>
      "! <em>with the internal name</em> DETM_AVAILABILITY_TIME_S_3
      BEGIN OF tys_parameters_11,
        "! ATPCheckingRule
        atpchecking_rule    TYPE c LENGTH 2,
        "! _DocumentAttributes
        document_attributes TYPE tys_d_detm_availy_doc_attribut,
      END OF tys_parameters_11,
      "! <p class="shorttext synchronized">List of TYS_PARAMETERS_11</p>
      tyt_parameters_11 TYPE STANDARD TABLE OF tys_parameters_11 WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">ATPRlvtProductMRPAreaBatch_Type</p>
      BEGIN OF tys_atprlvt_product_mrparea_ba,
        "! <em>Key property</em> Product
        product      TYPE c LENGTH 40,
        "! <em>Key property</em> MRPArea
        mrparea      TYPE c LENGTH 10,
        "! <em>Key property</em> Batch
        batch        TYPE c LENGTH 10,
        "! SAP__Messages
        sap_messages TYPE tyt_sap_message,
        "! odata.etag
        etag         TYPE string,
      END OF tys_atprlvt_product_mrparea_ba,
      "! <p class="shorttext synchronized">List of ATPRlvtProductMRPAreaBatch_Type</p>
      tyt_atprlvt_product_mrparea_ba TYPE STANDARD TABLE OF tys_atprlvt_product_mrparea_ba WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">ATPRlvtProductMRPArea_Type</p>
      BEGIN OF tys_atprlvt_product_mrparea_ty,
        "! <em>Key property</em> Product
        product      TYPE c LENGTH 40,
        "! <em>Key property</em> MRPArea
        mrparea      TYPE c LENGTH 10,
        "! SAP__Messages
        sap_messages TYPE tyt_sap_message,
        "! odata.etag
        etag         TYPE string,
      END OF tys_atprlvt_product_mrparea_ty,
      "! <p class="shorttext synchronized">List of ATPRlvtProductMRPArea_Type</p>
      tyt_atprlvt_product_mrparea_ty TYPE STANDARD TABLE OF tys_atprlvt_product_mrparea_ty WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">ATPRlvtProductStorLoc_Type</p>
      BEGIN OF tys_atprlvt_product_stor_loc_t,
        "! <em>Key property</em> Product
        product          TYPE c LENGTH 40,
        "! <em>Key property</em> StorageLocation
        storage_location TYPE c LENGTH 4,
        "! <em>Key property</em> MRPArea
        mrparea          TYPE c LENGTH 10,
        "! SAP__Messages
        sap_messages     TYPE tyt_sap_message,
        "! odata.etag
        etag             TYPE string,
      END OF tys_atprlvt_product_stor_loc_t,
      "! <p class="shorttext synchronized">List of ATPRlvtProductStorLoc_Type</p>
      tyt_atprlvt_product_stor_loc_t TYPE STANDARD TABLE OF tys_atprlvt_product_stor_loc_t WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">ATPRlvtProdAssgdSoldToPty_Type</p>
      BEGIN OF tys_atprlvt_prod_assgd_sold_to,
        "! <em>Key property</em> Product
        product                    TYPE c LENGTH 40,
        "! <em>Key property</em> MRPArea
        mrparea                    TYPE c LENGTH 10,
        "! <em>Key property</em> SoldToParty
        sold_to_party              TYPE c LENGTH 10,
        "! <em>Key property</em> SoldToPartySpecialStockType
        sold_to_party_special_stoc TYPE c LENGTH 1,
        "! Plant
        plant                      TYPE c LENGTH 4,
        "! SAP__Messages
        sap_messages               TYPE tyt_sap_message,
        "! odata.etag
        etag                       TYPE string,
      END OF tys_atprlvt_prod_assgd_sold_to,
      "! <p class="shorttext synchronized">List of ATPRlvtProdAssgdSoldToPty_Type</p>
      tyt_atprlvt_prod_assgd_sold_to TYPE STANDARD TABLE OF tys_atprlvt_prod_assgd_sold_to WITH DEFAULT KEY.

    TYPES:
      "! <p class="shorttext synchronized">ATPRlvtProdSalesDocItem_Type</p>
      BEGIN OF tys_atprlvt_prod_sales_doc_ite,
        "! <em>Key property</em> Product
        product             TYPE c LENGTH 40,
        "! <em>Key property</em> MRPArea
        mrparea             TYPE c LENGTH 10,
        "! <em>Key property</em> SalesDocument
        sales_document      TYPE c LENGTH 10,
        "! <em>Key property</em> SalesDocumentItem
        sales_document_item TYPE c LENGTH 6,
        "! SAP__Messages
        sap_messages        TYPE tyt_sap_message,
        "! odata.etag
        etag                TYPE string,
      END OF tys_atprlvt_prod_sales_doc_ite,
      "! <p class="shorttext synchronized">List of ATPRlvtProdSalesDocItem_Type</p>
      tyt_atprlvt_prod_sales_doc_ite TYPE STANDARD TABLE OF tys_atprlvt_prod_sales_doc_ite WITH DEFAULT KEY.


    CONSTANTS:
      "! <p class="shorttext synchronized">Internal Names of the entity sets</p>
      BEGIN OF gcs_entity_set,
        "! ProductAssignedSalesDocItem
        "! <br/> Collection of type 'ATPRlvtProdSalesDocItem_Type'
        product_assigned_sales_doc TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'PRODUCT_ASSIGNED_SALES_DOC',
        "! ProductAssignedSoldToParty
        "! <br/> Collection of type 'ATPRlvtProdAssgdSoldToPty_Type'
        product_assigned_sold_to_p TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'PRODUCT_ASSIGNED_SOLD_TO_P',
        "! ProductMRPArea
        "! <br/> Collection of type 'ATPRlvtProductMRPArea_Type'
        product_mrparea            TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'PRODUCT_MRPAREA',
        "! ProductMRPAreaBatch
        "! <br/> Collection of type 'ATPRlvtProductMRPAreaBatch_Type'
        product_mrparea_batch      TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'PRODUCT_MRPAREA_BATCH',
        "! ProductStorageLocation
        "! <br/> Collection of type 'ATPRlvtProductStorLoc_Type'
        product_storage_location   TYPE /iwbep/if_cp_runtime_types=>ty_entity_set_name VALUE 'PRODUCT_STORAGE_LOCATION',
      END OF gcs_entity_set .

    CONSTANTS:
      "! <p class="shorttext synchronized">Internal Names of the bound actions</p>
      BEGIN OF gcs_bound_action,
        "! DetermineAvailabilityAtDateTme
        "! <em>bound against entity type</em> ATPRlvtProductStorLoc_Type
        "! <br/> See structure type {@link ..tys_parameters_1} for the parameters
        determine_availability_at  TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'DETERMINE_AVAILABILITY_AT',
        "! DetermineAvailabilityAtDateTme
        "! <em>bound against entity type</em> ATPRlvtProductMRPAreaBatch_Type
        "! <br/> See structure type {@link ..tys_parameters_4} for the parameters
        determine_availability_a_2 TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'DETERMINE_AVAILABILITY_A_2',
        "! DetermineAvailabilityAtDateTme
        "! <em>bound against entity type</em> ATPRlvtProductMRPArea_Type
        "! <br/> See structure type {@link ..tys_parameters_5} for the parameters
        determine_availability_a_3 TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'DETERMINE_AVAILABILITY_A_3',
        "! DetermineAvailabilityOfQty
        "! <em>bound against entity type</em> ATPRlvtProductMRPArea_Type
        "! <br/> See structure type {@link ..tys_parameters_6} for the parameters
        determine_availability_of  TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'DETERMINE_AVAILABILITY_OF',
        "! DetermineAvailabilityOfQty
        "! <em>bound against entity type</em> ATPRlvtProductMRPAreaBatch_Type
        "! <br/> See structure type {@link ..tys_parameters_7} for the parameters
        determine_availability_o_2 TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'DETERMINE_AVAILABILITY_O_2',
        "! DetermineAvailabilityOfQty
        "! <em>bound against entity type</em> ATPRlvtProductStorLoc_Type
        "! <br/> See structure type {@link ..tys_parameters_8} for the parameters
        determine_availability_o_3 TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'DETERMINE_AVAILABILITY_O_3',
        "! DetmAvailabilityTimeSeries
        "! <em>bound against entity type</em> ATPRlvtProdSalesDocItem_Type
        "! <br/> See structure type {@link ..tys_parameters_9} for the parameters
        detm_availability_time_ser TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'DETM_AVAILABILITY_TIME_SER',
        "! DetmAvailabilityTimeSeries
        "! <em>bound against entity type</em> ATPRlvtProductMRPAreaBatch_Type
        "! <br/> See structure type {@link ..tys_parameters_10} for the parameters
        detm_availability_time_s_2 TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'DETM_AVAILABILITY_TIME_S_2',
        "! DetmAvailabilityTimeSeries
        "! <em>bound against entity type</em> ATPRlvtProdAssgdSoldToPty_Type
        "! <br/> See structure type {@link ..tys_parameters_11} for the parameters
        detm_availability_time_s_3 TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'DETM_AVAILABILITY_TIME_S_3',
        "! DetmAvailabilityTimeSeries
        "! <em>bound against entity type</em> ATPRlvtProductMRPArea_Type
        "! <br/> See structure type {@link ..tys_parameters_2} for the parameters
        detm_availability_time_s_4 TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'DETM_AVAILABILITY_TIME_S_4',
        "! DetmAvailabilityTimeSeries
        "! <em>bound against entity type</em> ATPRlvtProductStorLoc_Type
        "! <br/> See structure type {@link ..tys_parameters_3} for the parameters
        detm_availability_time_s_5 TYPE /iwbep/if_v4_pm_types=>ty_internal_name VALUE 'DETM_AVAILABILITY_TIME_S_5',
      END OF gcs_bound_action.

    CONSTANTS:
      "! <p class="shorttext synchronized">Internal names for complex types</p>
      BEGIN OF gcs_complex_type,
        "! <p class="shorttext synchronized">Internal names for D_AvailyDetmAvailyAtDteTmeR</p>
        "! See also structure type {@link ..tys_d_availy_detm_availy_at_dt}
        BEGIN OF d_availy_detm_availy_at_dt,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF d_availy_detm_availy_at_dt,
        "! <p class="shorttext synchronized">Internal names for D_AvailyDetmAvailyOfQtyR</p>
        "! See also structure type {@link ..tys_d_availy_detm_availy_of_qt}
        BEGIN OF d_availy_detm_availy_of_qt,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF d_availy_detm_availy_of_qt,
        "! <p class="shorttext synchronized">Internal names for D_AvailyDetmAvailyTmeSersR</p>
        "! See also structure type {@link ..tys_d_availy_detm_availy_tme_s}
        BEGIN OF d_availy_detm_availy_tme_s,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF d_availy_detm_availy_tme_s,
        "! <p class="shorttext synchronized">Internal names for D_DetmAvailyCharcValueP</p>
        "! See also structure type {@link ..tys_d_detm_availy_charc_value}
        BEGIN OF d_detm_availy_charc_value,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF d_detm_availy_charc_value,
        "! <p class="shorttext synchronized">Internal names for D_DetmAvailyDocAttributeP</p>
        "! See also structure type {@link ..tys_d_detm_availy_doc_attribut}
        BEGIN OF d_detm_availy_doc_attribut,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF d_detm_availy_doc_attribut,
        "! <p class="shorttext synchronized">Internal names for SAP__Message</p>
        "! See also structure type {@link ..tys_sap_message}
        BEGIN OF sap_message,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF sap_message,
      END OF gcs_complex_type.

    CONSTANTS:
      "! <p class="shorttext synchronized">Internal names for entity types</p>
      BEGIN OF gcs_entity_type,
        "! <p class="shorttext synchronized">Internal names for ATPRlvtProductMRPAreaBatch_Type</p>
        "! See also structure type {@link ..tys_atprlvt_product_mrparea_ba}
        BEGIN OF atprlvt_product_mrparea_ba,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF atprlvt_product_mrparea_ba,
        "! <p class="shorttext synchronized">Internal names for ATPRlvtProductMRPArea_Type</p>
        "! See also structure type {@link ..tys_atprlvt_product_mrparea_ty}
        BEGIN OF atprlvt_product_mrparea_ty,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF atprlvt_product_mrparea_ty,
        "! <p class="shorttext synchronized">Internal names for ATPRlvtProductStorLoc_Type</p>
        "! See also structure type {@link ..tys_atprlvt_product_stor_loc_t}
        BEGIN OF atprlvt_product_stor_loc_t,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF atprlvt_product_stor_loc_t,
        "! <p class="shorttext synchronized">Internal names for ATPRlvtProdAssgdSoldToPty_Type</p>
        "! See also structure type {@link ..tys_atprlvt_prod_assgd_sold_to}
        BEGIN OF atprlvt_prod_assgd_sold_to,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF atprlvt_prod_assgd_sold_to,
        "! <p class="shorttext synchronized">Internal names for ATPRlvtProdSalesDocItem_Type</p>
        "! See also structure type {@link ..tys_atprlvt_prod_sales_doc_ite}
        BEGIN OF atprlvt_prod_sales_doc_ite,
          "! <p class="shorttext synchronized">Navigation properties</p>
          BEGIN OF navigation,
            "! Dummy field - Structure must not be empty
            dummy TYPE int1 VALUE 0,
          END OF navigation,
        END OF atprlvt_prod_sales_doc_ite,
      END OF gcs_entity_type.


    METHODS /iwbep/if_v4_mp_basic_pm~define REDEFINITION.


  PRIVATE SECTION.

    "! <p class="shorttext synchronized">Model</p>
    DATA mo_model TYPE REF TO /iwbep/if_v4_pm_model.


    "! <p class="shorttext synchronized">Define D_AvailyDetmAvailyAtDteTmeR</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_d_availy_detm_availy_at_dt RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define D_AvailyDetmAvailyOfQtyR</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_d_availy_detm_availy_of_qt RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define D_AvailyDetmAvailyTmeSersR</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_d_availy_detm_availy_tme_s RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define D_DetmAvailyCharcValueP</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_d_detm_availy_charc_value RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define D_DetmAvailyDocAttributeP</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_d_detm_availy_doc_attribut RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define SAP__Message</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_sap_message RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define ATPRlvtProductMRPAreaBatch_Type</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_atprlvt_product_mrparea_ba RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define ATPRlvtProductMRPArea_Type</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_atprlvt_product_mrparea_ty RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define ATPRlvtProductStorLoc_Type</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_atprlvt_product_stor_loc_t RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define ATPRlvtProdAssgdSoldToPty_Type</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_atprlvt_prod_assgd_sold_to RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define ATPRlvtProdSalesDocItem_Type</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_atprlvt_prod_sales_doc_ite RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define DetermineAvailabilityAtDateTme</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_determine_availability_at RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define DetermineAvailabilityAtDateTme</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_determine_availability_a_2 RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define DetermineAvailabilityAtDateTme</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_determine_availability_a_3 RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define DetermineAvailabilityOfQty</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_determine_availability_of RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define DetermineAvailabilityOfQty</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_determine_availability_o_2 RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define DetermineAvailabilityOfQty</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_determine_availability_o_3 RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define DetmAvailabilityTimeSeries</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_detm_availability_time_ser RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define DetmAvailabilityTimeSeries</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_detm_availability_time_s_2 RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define DetmAvailabilityTimeSeries</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_detm_availability_time_s_3 RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define DetmAvailabilityTimeSeries</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_detm_availability_time_s_4 RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define DetmAvailabilityTimeSeries</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS def_detm_availability_time_s_5 RAISING /iwbep/cx_gateway.

    "! <p class="shorttext synchronized">Define all primitive types</p>
    "! @raising /iwbep/cx_gateway | <p class="shorttext synchronized">Gateway Exception</p>
    METHODS define_primitive_types RAISING /iwbep/cx_gateway.

ENDCLASS.



CLASS ZSM_MATERIALAVAIL IMPLEMENTATION.


  METHOD /iwbep/if_v4_mp_basic_pm~define.

    mo_model = io_model.
    mo_model->set_schema_namespace( 'com.sap.gateway.srvd_a2x.api_product_availy_info.v0001' ) ##NO_TEXT.

    def_d_availy_detm_availy_at_dt( ).
    def_d_availy_detm_availy_of_qt( ).
    def_d_availy_detm_availy_tme_s( ).
    def_d_detm_availy_charc_value( ).
    def_d_detm_availy_doc_attribut( ).
    def_sap_message( ).
    def_atprlvt_product_mrparea_ba( ).
    def_atprlvt_product_mrparea_ty( ).
    def_atprlvt_product_stor_loc_t( ).
    def_atprlvt_prod_assgd_sold_to( ).
    def_atprlvt_prod_sales_doc_ite( ).
    def_determine_availability_at( ).
    def_determine_availability_a_2( ).
    def_determine_availability_a_3( ).
    def_determine_availability_of( ).
    def_determine_availability_o_2( ).
    def_determine_availability_o_3( ).
    def_detm_availability_time_ser( ).
    def_detm_availability_time_s_2( ).
    def_detm_availability_time_s_3( ).
    def_detm_availability_time_s_4( ).
    def_detm_availability_time_s_5( ).
    define_primitive_types( ).

  ENDMETHOD.


  METHOD define_primitive_types.

    DATA lo_primitive_type TYPE REF TO /iwbep/if_v4_pm_prim_type.


    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'ATPCHECKING_RULE'
                            iv_element             = VALUE tys_types_for_prim_types-atpchecking_rule( ) ).
    lo_primitive_type->set_edm_type( 'String' ) ##NO_TEXT.

    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'ATPCHECKING_RULE_10'
                            iv_element             = VALUE tys_types_for_prim_types-atpchecking_rule_10( ) ).
    lo_primitive_type->set_edm_type( 'String' ) ##NO_TEXT.

    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'ATPCHECKING_RULE_11'
                            iv_element             = VALUE tys_types_for_prim_types-atpchecking_rule_11( ) ).
    lo_primitive_type->set_edm_type( 'String' ) ##NO_TEXT.

    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'ATPCHECKING_RULE_2'
                            iv_element             = VALUE tys_types_for_prim_types-atpchecking_rule_2( ) ).
    lo_primitive_type->set_edm_type( 'String' ) ##NO_TEXT.

    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'ATPCHECKING_RULE_3'
                            iv_element             = VALUE tys_types_for_prim_types-atpchecking_rule_3( ) ).
    lo_primitive_type->set_edm_type( 'String' ) ##NO_TEXT.

    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'ATPCHECKING_RULE_4'
                            iv_element             = VALUE tys_types_for_prim_types-atpchecking_rule_4( ) ).
    lo_primitive_type->set_edm_type( 'String' ) ##NO_TEXT.

    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'ATPCHECKING_RULE_5'
                            iv_element             = VALUE tys_types_for_prim_types-atpchecking_rule_5( ) ).
    lo_primitive_type->set_edm_type( 'String' ) ##NO_TEXT.

    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'ATPCHECKING_RULE_6'
                            iv_element             = VALUE tys_types_for_prim_types-atpchecking_rule_6( ) ).
    lo_primitive_type->set_edm_type( 'String' ) ##NO_TEXT.

    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'ATPCHECKING_RULE_7'
                            iv_element             = VALUE tys_types_for_prim_types-atpchecking_rule_7( ) ).
    lo_primitive_type->set_edm_type( 'String' ) ##NO_TEXT.

    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'ATPCHECKING_RULE_8'
                            iv_element             = VALUE tys_types_for_prim_types-atpchecking_rule_8( ) ).
    lo_primitive_type->set_edm_type( 'String' ) ##NO_TEXT.

    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'ATPCHECKING_RULE_9'
                            iv_element             = VALUE tys_types_for_prim_types-atpchecking_rule_9( ) ).
    lo_primitive_type->set_edm_type( 'String' ) ##NO_TEXT.

    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'AVAILABLE_QUANTITY_IN_BASE'
                            iv_element             = VALUE tys_types_for_prim_types-available_quantity_in_base( ) ).
    lo_primitive_type->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_type->set_precision( 15 ) ##NUMBER_OK.
    lo_primitive_type->set_scale( 3 ) ##NUMBER_OK.

    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'AVAILABLE_QUANTITY_IN_BA_2'
                            iv_element             = VALUE tys_types_for_prim_types-available_quantity_in_ba_2( ) ).
    lo_primitive_type->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_type->set_precision( 15 ) ##NUMBER_OK.
    lo_primitive_type->set_scale( 3 ) ##NUMBER_OK.

    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'AVAILABLE_QUANTITY_IN_BA_3'
                            iv_element             = VALUE tys_types_for_prim_types-available_quantity_in_ba_3( ) ).
    lo_primitive_type->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_type->set_precision( 15 ) ##NUMBER_OK.
    lo_primitive_type->set_scale( 3 ) ##NUMBER_OK.

    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'BASE_UNIT'
                            iv_element             = VALUE tys_types_for_prim_types-base_unit( ) ).
    lo_primitive_type->set_edm_type( 'String' ) ##NO_TEXT.

    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'BASE_UNIT_2'
                            iv_element             = VALUE tys_types_for_prim_types-base_unit_2( ) ).
    lo_primitive_type->set_edm_type( 'String' ) ##NO_TEXT.

    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'BASE_UNIT_3'
                            iv_element             = VALUE tys_types_for_prim_types-base_unit_3( ) ).
    lo_primitive_type->set_edm_type( 'String' ) ##NO_TEXT.

    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'PRODUCT_AVAILABILITY_UTCDA'
                            iv_element             = VALUE tys_types_for_prim_types-product_availability_utcda( ) ).
    lo_primitive_type->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.

    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'PRODUCT_AVAILABILITY_UTC_2'
                            iv_element             = VALUE tys_types_for_prim_types-product_availability_utc_2( ) ).
    lo_primitive_type->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.

    lo_primitive_type = mo_model->create_primitive_type_by_elem(
                            iv_primitive_type_name = 'PRODUCT_AVAILABILITY_UTC_3'
                            iv_element             = VALUE tys_types_for_prim_types-product_availability_utc_3( ) ).
    lo_primitive_type->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.

  ENDMETHOD.


  METHOD def_atprlvt_product_mrparea_ba.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'ATPRLVT_PRODUCT_MRPAREA_BA'
                                    is_structure              = VALUE tys_atprlvt_product_mrparea_ba( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'ATPRlvtProductMRPAreaBatch_Type' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'PRODUCT_MRPAREA_BATCH' ).
    lo_entity_set->set_edm_name( 'ProductMRPAreaBatch' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'PRODUCT' ).
    lo_primitive_property->set_edm_name( 'Product' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 40 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'MRPAREA' ).
    lo_primitive_property->set_edm_name( 'MRPArea' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'BATCH' ).
    lo_primitive_property->set_edm_name( 'Batch' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_complex_property = lo_entity_type->create_complex_property( 'SAP_MESSAGES' ).
    lo_complex_property->set_edm_name( 'SAP__Messages' ) ##NO_TEXT.
    lo_complex_property->set_complex_type( 'SAP_MESSAGE' ).
    lo_complex_property->set_is_collection( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ETAG' ).
    lo_primitive_property->set_edm_name( 'ETAG' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->use_as_etag( ).
    lo_primitive_property->set_is_technical( ).

  ENDMETHOD.


  METHOD def_atprlvt_product_mrparea_ty.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'ATPRLVT_PRODUCT_MRPAREA_TY'
                                    is_structure              = VALUE tys_atprlvt_product_mrparea_ty( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'ATPRlvtProductMRPArea_Type' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'PRODUCT_MRPAREA' ).
    lo_entity_set->set_edm_name( 'ProductMRPArea' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'PRODUCT' ).
    lo_primitive_property->set_edm_name( 'Product' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 40 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'MRPAREA' ).
    lo_primitive_property->set_edm_name( 'MRPArea' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_complex_property = lo_entity_type->create_complex_property( 'SAP_MESSAGES' ).
    lo_complex_property->set_edm_name( 'SAP__Messages' ) ##NO_TEXT.
    lo_complex_property->set_complex_type( 'SAP_MESSAGE' ).
    lo_complex_property->set_is_collection( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ETAG' ).
    lo_primitive_property->set_edm_name( 'ETAG' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->use_as_etag( ).
    lo_primitive_property->set_is_technical( ).

  ENDMETHOD.


  METHOD def_atprlvt_product_stor_loc_t.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'ATPRLVT_PRODUCT_STOR_LOC_T'
                                    is_structure              = VALUE tys_atprlvt_product_stor_loc_t( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'ATPRlvtProductStorLoc_Type' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'PRODUCT_STORAGE_LOCATION' ).
    lo_entity_set->set_edm_name( 'ProductStorageLocation' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'PRODUCT' ).
    lo_primitive_property->set_edm_name( 'Product' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 40 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'STORAGE_LOCATION' ).
    lo_primitive_property->set_edm_name( 'StorageLocation' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 4 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'MRPAREA' ).
    lo_primitive_property->set_edm_name( 'MRPArea' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_complex_property = lo_entity_type->create_complex_property( 'SAP_MESSAGES' ).
    lo_complex_property->set_edm_name( 'SAP__Messages' ) ##NO_TEXT.
    lo_complex_property->set_complex_type( 'SAP_MESSAGE' ).
    lo_complex_property->set_is_collection( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ETAG' ).
    lo_primitive_property->set_edm_name( 'ETAG' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->use_as_etag( ).
    lo_primitive_property->set_is_technical( ).

  ENDMETHOD.


  METHOD def_atprlvt_prod_assgd_sold_to.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'ATPRLVT_PROD_ASSGD_SOLD_TO'
                                    is_structure              = VALUE tys_atprlvt_prod_assgd_sold_to( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'ATPRlvtProdAssgdSoldToPty_Type' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'PRODUCT_ASSIGNED_SOLD_TO_P' ).
    lo_entity_set->set_edm_name( 'ProductAssignedSoldToParty' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'PRODUCT' ).
    lo_primitive_property->set_edm_name( 'Product' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 40 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'MRPAREA' ).
    lo_primitive_property->set_edm_name( 'MRPArea' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'SOLD_TO_PARTY' ).
    lo_primitive_property->set_edm_name( 'SoldToParty' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'SOLD_TO_PARTY_SPECIAL_STOC' ).
    lo_primitive_property->set_edm_name( 'SoldToPartySpecialStockType' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 1 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'PLANT' ).
    lo_primitive_property->set_edm_name( 'Plant' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 4 ) ##NUMBER_OK.

    lo_complex_property = lo_entity_type->create_complex_property( 'SAP_MESSAGES' ).
    lo_complex_property->set_edm_name( 'SAP__Messages' ) ##NO_TEXT.
    lo_complex_property->set_complex_type( 'SAP_MESSAGE' ).
    lo_complex_property->set_is_collection( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ETAG' ).
    lo_primitive_property->set_edm_name( 'ETAG' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->use_as_etag( ).
    lo_primitive_property->set_is_technical( ).

  ENDMETHOD.


  METHOD def_atprlvt_prod_sales_doc_ite.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_entity_type         TYPE REF TO /iwbep/if_v4_pm_entity_type,
      lo_entity_set          TYPE REF TO /iwbep/if_v4_pm_entity_set,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_entity_type = mo_model->create_entity_type_by_struct(
                                    iv_entity_type_name       = 'ATPRLVT_PROD_SALES_DOC_ITE'
                                    is_structure              = VALUE tys_atprlvt_prod_sales_doc_ite( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_entity_type->set_edm_name( 'ATPRlvtProdSalesDocItem_Type' ) ##NO_TEXT.


    lo_entity_set = lo_entity_type->create_entity_set( 'PRODUCT_ASSIGNED_SALES_DOC' ).
    lo_entity_set->set_edm_name( 'ProductAssignedSalesDocItem' ) ##NO_TEXT.


    lo_primitive_property = lo_entity_type->get_primitive_property( 'PRODUCT' ).
    lo_primitive_property->set_edm_name( 'Product' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 40 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'MRPAREA' ).
    lo_primitive_property->set_edm_name( 'MRPArea' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'SALES_DOCUMENT' ).
    lo_primitive_property->set_edm_name( 'SalesDocument' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 10 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'SALES_DOCUMENT_ITEM' ).
    lo_primitive_property->set_edm_name( 'SalesDocumentItem' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 6 ) ##NUMBER_OK.
    lo_primitive_property->set_is_key( ).

    lo_complex_property = lo_entity_type->create_complex_property( 'SAP_MESSAGES' ).
    lo_complex_property->set_edm_name( 'SAP__Messages' ) ##NO_TEXT.
    lo_complex_property->set_complex_type( 'SAP_MESSAGE' ).
    lo_complex_property->set_is_collection( ).

    lo_primitive_property = lo_entity_type->get_primitive_property( 'ETAG' ).
    lo_primitive_property->set_edm_name( 'ETAG' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->use_as_etag( ).
    lo_primitive_property->set_is_technical( ).

  ENDMETHOD.


  METHOD def_determine_availability_at.

    DATA:
      lo_action        TYPE REF TO /iwbep/if_v4_pm_action,
      lo_action_import TYPE REF TO /iwbep/if_v4_pm_action_imp,
      lo_parameter     TYPE REF TO /iwbep/if_v4_pm_act_param,
      lo_return        TYPE REF TO /iwbep/if_v4_pm_act_return.


    lo_action = mo_model->create_action( 'DETERMINE_AVAILABILITY_AT' ).
    lo_action->set_edm_name( 'DetermineAvailabilityAtDateTme' ) ##NO_TEXT.
    lo_action->create_complex_prop_for_vcs( 'VALUE_CONTROLS' ).

    " Name of the runtime structure that represents the parameters of this operation
    lo_action->/iwbep/if_v4_pm_ac_advanced~set_parameter_structure_info( VALUE tys_parameters_1( ) ).


    lo_parameter = lo_action->create_parameter( 'IT' ).
    lo_parameter->set_edm_name( '_it' ) ##NO_TEXT.
    lo_parameter->set_entity_type( 'ATPRLVT_PRODUCT_STOR_LOC_T' ).
    lo_parameter->set_is_binding_parameter( ).

    lo_parameter = lo_action->create_parameter( 'ATPCHECKING_RULE' ).
    lo_parameter->set_edm_name( 'ATPCheckingRule' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'ATPCHECKING_RULE' ).

    lo_parameter = lo_action->create_parameter( 'PRODUCT_AVAILABILITY_UTCDA' ).
    lo_parameter->set_edm_name( 'ProductAvailabilityUTCDateTime' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'PRODUCT_AVAILABILITY_UTCDA' ).
    lo_parameter->create_vcs_value_control( ).
    lo_parameter->set_is_nullable( ).

    lo_parameter = lo_action->create_parameter( 'DOCUMENT_ATTRIBUTES' ).
    lo_parameter->set_edm_name( '_DocumentAttributes' ) ##NO_TEXT.
    lo_parameter->set_complex_type( 'D_DETM_AVAILY_DOC_ATTRIBUT' ).

    lo_return = lo_action->create_return( ).
    lo_return->set_complex_type( 'D_AVAILY_DETM_AVAILY_AT_DT' ).
    lo_return->set_is_nullable( ).

  ENDMETHOD.


  METHOD def_determine_availability_a_2.

    DATA:
      lo_action        TYPE REF TO /iwbep/if_v4_pm_action,
      lo_action_import TYPE REF TO /iwbep/if_v4_pm_action_imp,
      lo_parameter     TYPE REF TO /iwbep/if_v4_pm_act_param,
      lo_return        TYPE REF TO /iwbep/if_v4_pm_act_return.


    lo_action = mo_model->create_action( 'DETERMINE_AVAILABILITY_A_2' ).
    lo_action->set_edm_name( 'DetermineAvailabilityAtDateTme' ) ##NO_TEXT.
    lo_action->create_complex_prop_for_vcs( 'VALUE_CONTROLS' ).

    " Name of the runtime structure that represents the parameters of this operation
    lo_action->/iwbep/if_v4_pm_ac_advanced~set_parameter_structure_info( VALUE tys_parameters_4( ) ).


    lo_parameter = lo_action->create_parameter( 'IT' ).
    lo_parameter->set_edm_name( '_it' ) ##NO_TEXT.
    lo_parameter->set_entity_type( 'ATPRLVT_PRODUCT_MRPAREA_BA' ).
    lo_parameter->set_is_binding_parameter( ).

    lo_parameter = lo_action->create_parameter( 'ATPCHECKING_RULE' ).
    lo_parameter->set_edm_name( 'ATPCheckingRule' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'ATPCHECKING_RULE_3' ).

    lo_parameter = lo_action->create_parameter( 'PRODUCT_AVAILABILITY_UTCDA' ).
    lo_parameter->set_edm_name( 'ProductAvailabilityUTCDateTime' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'PRODUCT_AVAILABILITY_UTC_2' ).
    lo_parameter->create_vcs_value_control( ).
    lo_parameter->set_is_nullable( ).

    lo_parameter = lo_action->create_parameter( 'DOCUMENT_ATTRIBUTES' ).
    lo_parameter->set_edm_name( '_DocumentAttributes' ) ##NO_TEXT.
    lo_parameter->set_complex_type( 'D_DETM_AVAILY_DOC_ATTRIBUT' ).

    lo_return = lo_action->create_return( ).
    lo_return->set_complex_type( 'D_AVAILY_DETM_AVAILY_AT_DT' ).
    lo_return->set_is_nullable( ).

  ENDMETHOD.


  METHOD def_determine_availability_a_3.

    DATA:
      lo_action        TYPE REF TO /iwbep/if_v4_pm_action,
      lo_action_import TYPE REF TO /iwbep/if_v4_pm_action_imp,
      lo_parameter     TYPE REF TO /iwbep/if_v4_pm_act_param,
      lo_return        TYPE REF TO /iwbep/if_v4_pm_act_return.


    lo_action = mo_model->create_action( 'DETERMINE_AVAILABILITY_A_3' ).
    lo_action->set_edm_name( 'DetermineAvailabilityAtDateTme' ) ##NO_TEXT.
    lo_action->create_complex_prop_for_vcs( 'VALUE_CONTROLS' ).

    " Name of the runtime structure that represents the parameters of this operation
    lo_action->/iwbep/if_v4_pm_ac_advanced~set_parameter_structure_info( VALUE tys_parameters_5( ) ).


    lo_parameter = lo_action->create_parameter( 'IT' ).
    lo_parameter->set_edm_name( '_it' ) ##NO_TEXT.
    lo_parameter->set_entity_type( 'ATPRLVT_PRODUCT_MRPAREA_TY' ).
    lo_parameter->set_is_binding_parameter( ).

    lo_parameter = lo_action->create_parameter( 'ATPCHECKING_RULE' ).
    lo_parameter->set_edm_name( 'ATPCheckingRule' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'ATPCHECKING_RULE_4' ).

    lo_parameter = lo_action->create_parameter( 'PRODUCT_AVAILABILITY_UTCDA' ).
    lo_parameter->set_edm_name( 'ProductAvailabilityUTCDateTime' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'PRODUCT_AVAILABILITY_UTC_3' ).
    lo_parameter->create_vcs_value_control( ).
    lo_parameter->set_is_nullable( ).

    lo_parameter = lo_action->create_parameter( 'DOCUMENT_ATTRIBUTES' ).
    lo_parameter->set_edm_name( '_DocumentAttributes' ) ##NO_TEXT.
    lo_parameter->set_complex_type( 'D_DETM_AVAILY_DOC_ATTRIBUT' ).

    lo_return = lo_action->create_return( ).
    lo_return->set_complex_type( 'D_AVAILY_DETM_AVAILY_AT_DT' ).
    lo_return->set_is_nullable( ).

  ENDMETHOD.


  METHOD def_determine_availability_of.

    DATA:
      lo_action        TYPE REF TO /iwbep/if_v4_pm_action,
      lo_action_import TYPE REF TO /iwbep/if_v4_pm_action_imp,
      lo_parameter     TYPE REF TO /iwbep/if_v4_pm_act_param,
      lo_return        TYPE REF TO /iwbep/if_v4_pm_act_return.


    lo_action = mo_model->create_action( 'DETERMINE_AVAILABILITY_OF' ).
    lo_action->set_edm_name( 'DetermineAvailabilityOfQty' ) ##NO_TEXT.

    " Name of the runtime structure that represents the parameters of this operation
    lo_action->/iwbep/if_v4_pm_ac_advanced~set_parameter_structure_info( VALUE tys_parameters_6( ) ).


    lo_parameter = lo_action->create_parameter( 'IT' ).
    lo_parameter->set_edm_name( '_it' ) ##NO_TEXT.
    lo_parameter->set_entity_type( 'ATPRLVT_PRODUCT_MRPAREA_TY' ).
    lo_parameter->set_is_binding_parameter( ).

    lo_parameter = lo_action->create_parameter( 'ATPCHECKING_RULE' ).
    lo_parameter->set_edm_name( 'ATPCheckingRule' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'ATPCHECKING_RULE_7' ).

    lo_parameter = lo_action->create_parameter( 'AVAILABLE_QUANTITY_IN_BASE' ).
    lo_parameter->set_edm_name( 'AvailableQuantityInBaseUnit' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'AVAILABLE_QUANTITY_IN_BASE' ).

    lo_parameter = lo_action->create_parameter( 'BASE_UNIT' ).
    lo_parameter->set_edm_name( 'BaseUnit' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'BASE_UNIT' ).

    lo_parameter = lo_action->create_parameter( 'DOCUMENT_ATTRIBUTES' ).
    lo_parameter->set_edm_name( '_DocumentAttributes' ) ##NO_TEXT.
    lo_parameter->set_complex_type( 'D_DETM_AVAILY_DOC_ATTRIBUT' ).

    lo_return = lo_action->create_return( ).
    lo_return->set_complex_type( 'D_AVAILY_DETM_AVAILY_OF_QT' ).
    lo_return->set_is_nullable( ).

  ENDMETHOD.


  METHOD def_determine_availability_o_2.

    DATA:
      lo_action        TYPE REF TO /iwbep/if_v4_pm_action,
      lo_action_import TYPE REF TO /iwbep/if_v4_pm_action_imp,
      lo_parameter     TYPE REF TO /iwbep/if_v4_pm_act_param,
      lo_return        TYPE REF TO /iwbep/if_v4_pm_act_return.


    lo_action = mo_model->create_action( 'DETERMINE_AVAILABILITY_O_2' ).
    lo_action->set_edm_name( 'DetermineAvailabilityOfQty' ) ##NO_TEXT.

    " Name of the runtime structure that represents the parameters of this operation
    lo_action->/iwbep/if_v4_pm_ac_advanced~set_parameter_structure_info( VALUE tys_parameters_7( ) ).


    lo_parameter = lo_action->create_parameter( 'IT' ).
    lo_parameter->set_edm_name( '_it' ) ##NO_TEXT.
    lo_parameter->set_entity_type( 'ATPRLVT_PRODUCT_MRPAREA_BA' ).
    lo_parameter->set_is_binding_parameter( ).

    lo_parameter = lo_action->create_parameter( 'ATPCHECKING_RULE' ).
    lo_parameter->set_edm_name( 'ATPCheckingRule' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'ATPCHECKING_RULE_8' ).

    lo_parameter = lo_action->create_parameter( 'AVAILABLE_QUANTITY_IN_BASE' ).
    lo_parameter->set_edm_name( 'AvailableQuantityInBaseUnit' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'AVAILABLE_QUANTITY_IN_BA_2' ).

    lo_parameter = lo_action->create_parameter( 'BASE_UNIT' ).
    lo_parameter->set_edm_name( 'BaseUnit' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'BASE_UNIT_2' ).

    lo_parameter = lo_action->create_parameter( 'DOCUMENT_ATTRIBUTES' ).
    lo_parameter->set_edm_name( '_DocumentAttributes' ) ##NO_TEXT.
    lo_parameter->set_complex_type( 'D_DETM_AVAILY_DOC_ATTRIBUT' ).

    lo_return = lo_action->create_return( ).
    lo_return->set_complex_type( 'D_AVAILY_DETM_AVAILY_OF_QT' ).
    lo_return->set_is_nullable( ).

  ENDMETHOD.


  METHOD def_determine_availability_o_3.

    DATA:
      lo_action        TYPE REF TO /iwbep/if_v4_pm_action,
      lo_action_import TYPE REF TO /iwbep/if_v4_pm_action_imp,
      lo_parameter     TYPE REF TO /iwbep/if_v4_pm_act_param,
      lo_return        TYPE REF TO /iwbep/if_v4_pm_act_return.


    lo_action = mo_model->create_action( 'DETERMINE_AVAILABILITY_O_3' ).
    lo_action->set_edm_name( 'DetermineAvailabilityOfQty' ) ##NO_TEXT.

    " Name of the runtime structure that represents the parameters of this operation
    lo_action->/iwbep/if_v4_pm_ac_advanced~set_parameter_structure_info( VALUE tys_parameters_8( ) ).


    lo_parameter = lo_action->create_parameter( 'IT' ).
    lo_parameter->set_edm_name( '_it' ) ##NO_TEXT.
    lo_parameter->set_entity_type( 'ATPRLVT_PRODUCT_STOR_LOC_T' ).
    lo_parameter->set_is_binding_parameter( ).

    lo_parameter = lo_action->create_parameter( 'ATPCHECKING_RULE' ).
    lo_parameter->set_edm_name( 'ATPCheckingRule' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'ATPCHECKING_RULE_10' ).

    lo_parameter = lo_action->create_parameter( 'AVAILABLE_QUANTITY_IN_BASE' ).
    lo_parameter->set_edm_name( 'AvailableQuantityInBaseUnit' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'AVAILABLE_QUANTITY_IN_BA_3' ).

    lo_parameter = lo_action->create_parameter( 'BASE_UNIT' ).
    lo_parameter->set_edm_name( 'BaseUnit' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'BASE_UNIT_3' ).

    lo_parameter = lo_action->create_parameter( 'DOCUMENT_ATTRIBUTES' ).
    lo_parameter->set_edm_name( '_DocumentAttributes' ) ##NO_TEXT.
    lo_parameter->set_complex_type( 'D_DETM_AVAILY_DOC_ATTRIBUT' ).

    lo_return = lo_action->create_return( ).
    lo_return->set_complex_type( 'D_AVAILY_DETM_AVAILY_OF_QT' ).
    lo_return->set_is_nullable( ).

  ENDMETHOD.


  METHOD def_detm_availability_time_ser.

    DATA:
      lo_action        TYPE REF TO /iwbep/if_v4_pm_action,
      lo_action_import TYPE REF TO /iwbep/if_v4_pm_action_imp,
      lo_parameter     TYPE REF TO /iwbep/if_v4_pm_act_param,
      lo_return        TYPE REF TO /iwbep/if_v4_pm_act_return.


    lo_action = mo_model->create_action( 'DETM_AVAILABILITY_TIME_SER' ).
    lo_action->set_edm_name( 'DetmAvailabilityTimeSeries' ) ##NO_TEXT.

    " Name of the runtime structure that represents the parameters of this operation
    lo_action->/iwbep/if_v4_pm_ac_advanced~set_parameter_structure_info( VALUE tys_parameters_9( ) ).


    lo_parameter = lo_action->create_parameter( 'IT' ).
    lo_parameter->set_edm_name( '_it' ) ##NO_TEXT.
    lo_parameter->set_entity_type( 'ATPRLVT_PROD_SALES_DOC_ITE' ).
    lo_parameter->set_is_binding_parameter( ).

    lo_parameter = lo_action->create_parameter( 'ATPCHECKING_RULE' ).
    lo_parameter->set_edm_name( 'ATPCheckingRule' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'ATPCHECKING_RULE_2' ).

    lo_parameter = lo_action->create_parameter( 'DOCUMENT_ATTRIBUTES' ).
    lo_parameter->set_edm_name( '_DocumentAttributes' ) ##NO_TEXT.
    lo_parameter->set_complex_type( 'D_DETM_AVAILY_DOC_ATTRIBUT' ).

    lo_return = lo_action->create_return( ).
    lo_return->set_complex_type( 'D_AVAILY_DETM_AVAILY_TME_S' ).
    lo_return->set_is_collection( ).

  ENDMETHOD.


  METHOD def_detm_availability_time_s_2.

    DATA:
      lo_action        TYPE REF TO /iwbep/if_v4_pm_action,
      lo_action_import TYPE REF TO /iwbep/if_v4_pm_action_imp,
      lo_parameter     TYPE REF TO /iwbep/if_v4_pm_act_param,
      lo_return        TYPE REF TO /iwbep/if_v4_pm_act_return.


    lo_action = mo_model->create_action( 'DETM_AVAILABILITY_TIME_S_2' ).
    lo_action->set_edm_name( 'DetmAvailabilityTimeSeries' ) ##NO_TEXT.

    " Name of the runtime structure that represents the parameters of this operation
    lo_action->/iwbep/if_v4_pm_ac_advanced~set_parameter_structure_info( VALUE tys_parameters_10( ) ).


    lo_parameter = lo_action->create_parameter( 'IT' ).
    lo_parameter->set_edm_name( '_it' ) ##NO_TEXT.
    lo_parameter->set_entity_type( 'ATPRLVT_PRODUCT_MRPAREA_BA' ).
    lo_parameter->set_is_binding_parameter( ).

    lo_parameter = lo_action->create_parameter( 'ATPCHECKING_RULE' ).
    lo_parameter->set_edm_name( 'ATPCheckingRule' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'ATPCHECKING_RULE_5' ).

    lo_parameter = lo_action->create_parameter( 'DOCUMENT_ATTRIBUTES' ).
    lo_parameter->set_edm_name( '_DocumentAttributes' ) ##NO_TEXT.
    lo_parameter->set_complex_type( 'D_DETM_AVAILY_DOC_ATTRIBUT' ).

    lo_return = lo_action->create_return( ).
    lo_return->set_complex_type( 'D_AVAILY_DETM_AVAILY_TME_S' ).
    lo_return->set_is_collection( ).

  ENDMETHOD.


  METHOD def_detm_availability_time_s_3.

    DATA:
      lo_action        TYPE REF TO /iwbep/if_v4_pm_action,
      lo_action_import TYPE REF TO /iwbep/if_v4_pm_action_imp,
      lo_parameter     TYPE REF TO /iwbep/if_v4_pm_act_param,
      lo_return        TYPE REF TO /iwbep/if_v4_pm_act_return.


    lo_action = mo_model->create_action( 'DETM_AVAILABILITY_TIME_S_3' ).
    lo_action->set_edm_name( 'DetmAvailabilityTimeSeries' ) ##NO_TEXT.

    " Name of the runtime structure that represents the parameters of this operation
    lo_action->/iwbep/if_v4_pm_ac_advanced~set_parameter_structure_info( VALUE tys_parameters_11( ) ).


    lo_parameter = lo_action->create_parameter( 'IT' ).
    lo_parameter->set_edm_name( '_it' ) ##NO_TEXT.
    lo_parameter->set_entity_type( 'ATPRLVT_PROD_ASSGD_SOLD_TO' ).
    lo_parameter->set_is_binding_parameter( ).

    lo_parameter = lo_action->create_parameter( 'ATPCHECKING_RULE' ).
    lo_parameter->set_edm_name( 'ATPCheckingRule' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'ATPCHECKING_RULE_6' ).

    lo_parameter = lo_action->create_parameter( 'DOCUMENT_ATTRIBUTES' ).
    lo_parameter->set_edm_name( '_DocumentAttributes' ) ##NO_TEXT.
    lo_parameter->set_complex_type( 'D_DETM_AVAILY_DOC_ATTRIBUT' ).

    lo_return = lo_action->create_return( ).
    lo_return->set_complex_type( 'D_AVAILY_DETM_AVAILY_TME_S' ).
    lo_return->set_is_collection( ).

  ENDMETHOD.


  METHOD def_detm_availability_time_s_4.

    DATA:
      lo_action        TYPE REF TO /iwbep/if_v4_pm_action,
      lo_action_import TYPE REF TO /iwbep/if_v4_pm_action_imp,
      lo_parameter     TYPE REF TO /iwbep/if_v4_pm_act_param,
      lo_return        TYPE REF TO /iwbep/if_v4_pm_act_return.


    lo_action = mo_model->create_action( 'DETM_AVAILABILITY_TIME_S_4' ).
    lo_action->set_edm_name( 'DetmAvailabilityTimeSeries' ) ##NO_TEXT.

    " Name of the runtime structure that represents the parameters of this operation
    lo_action->/iwbep/if_v4_pm_ac_advanced~set_parameter_structure_info( VALUE tys_parameters_2( ) ).


    lo_parameter = lo_action->create_parameter( 'IT' ).
    lo_parameter->set_edm_name( '_it' ) ##NO_TEXT.
    lo_parameter->set_entity_type( 'ATPRLVT_PRODUCT_MRPAREA_TY' ).
    lo_parameter->set_is_binding_parameter( ).

    lo_parameter = lo_action->create_parameter( 'ATPCHECKING_RULE' ).
    lo_parameter->set_edm_name( 'ATPCheckingRule' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'ATPCHECKING_RULE_9' ).

    lo_parameter = lo_action->create_parameter( 'DOCUMENT_ATTRIBUTES' ).
    lo_parameter->set_edm_name( '_DocumentAttributes' ) ##NO_TEXT.
    lo_parameter->set_complex_type( 'D_DETM_AVAILY_DOC_ATTRIBUT' ).

    lo_return = lo_action->create_return( ).
    lo_return->set_complex_type( 'D_AVAILY_DETM_AVAILY_TME_S' ).
    lo_return->set_is_collection( ).

  ENDMETHOD.


  METHOD def_detm_availability_time_s_5.

    DATA:
      lo_action        TYPE REF TO /iwbep/if_v4_pm_action,
      lo_action_import TYPE REF TO /iwbep/if_v4_pm_action_imp,
      lo_parameter     TYPE REF TO /iwbep/if_v4_pm_act_param,
      lo_return        TYPE REF TO /iwbep/if_v4_pm_act_return.


    lo_action = mo_model->create_action( 'DETM_AVAILABILITY_TIME_S_5' ).
    lo_action->set_edm_name( 'DetmAvailabilityTimeSeries' ) ##NO_TEXT.

    " Name of the runtime structure that represents the parameters of this operation
    lo_action->/iwbep/if_v4_pm_ac_advanced~set_parameter_structure_info( VALUE tys_parameters_3( ) ).


    lo_parameter = lo_action->create_parameter( 'IT' ).
    lo_parameter->set_edm_name( '_it' ) ##NO_TEXT.
    lo_parameter->set_entity_type( 'ATPRLVT_PRODUCT_STOR_LOC_T' ).
    lo_parameter->set_is_binding_parameter( ).

    lo_parameter = lo_action->create_parameter( 'ATPCHECKING_RULE' ).
    lo_parameter->set_edm_name( 'ATPCheckingRule' ) ##NO_TEXT.
    lo_parameter->set_primitive_type( 'ATPCHECKING_RULE_11' ).

    lo_parameter = lo_action->create_parameter( 'DOCUMENT_ATTRIBUTES' ).
    lo_parameter->set_edm_name( '_DocumentAttributes' ) ##NO_TEXT.
    lo_parameter->set_complex_type( 'D_DETM_AVAILY_DOC_ATTRIBUT' ).

    lo_return = lo_action->create_return( ).
    lo_return->set_complex_type( 'D_AVAILY_DETM_AVAILY_TME_S' ).
    lo_return->set_is_collection( ).

  ENDMETHOD.


  METHOD def_d_availy_detm_availy_at_dt.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_complex_type        TYPE REF TO /iwbep/if_v4_pm_cplx_type,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_complex_type = mo_model->create_complex_type_by_struct(
                                    iv_complex_type_name      = 'D_AVAILY_DETM_AVAILY_AT_DT'
                                    is_structure              = VALUE tys_d_availy_detm_availy_at_dt( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_complex_type->set_edm_name( 'D_AvailyDetmAvailyAtDteTmeR' ) ##NO_TEXT.


    lo_primitive_property = lo_complex_type->get_primitive_property( 'AVAILABLE_QUANTITY_IN_BASE' ).
    lo_primitive_property->set_edm_name( 'AvailableQuantityInBaseUnit' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 15 ) ##NUMBER_OK.
    lo_primitive_property->set_scale( 3 ) ##NUMBER_OK.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'BASE_UNIT' ).
    lo_primitive_property->set_edm_name( 'BaseUnit' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 3 ) ##NUMBER_OK.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'BASE_UNIT_ISOCODE' ).
    lo_primitive_property->set_edm_name( 'BaseUnitISOCode' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 3 ) ##NUMBER_OK.

  ENDMETHOD.


  METHOD def_d_availy_detm_availy_of_qt.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_complex_type        TYPE REF TO /iwbep/if_v4_pm_cplx_type,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_complex_type = mo_model->create_complex_type_by_struct(
                                    iv_complex_type_name      = 'D_AVAILY_DETM_AVAILY_OF_QT'
                                    is_structure              = VALUE tys_d_availy_detm_availy_of_qt( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_complex_type->set_edm_name( 'D_AvailyDetmAvailyOfQtyR' ) ##NO_TEXT.
    lo_complex_type->create_complex_prop_for_vcs( 'VALUE_CONTROLS' ).


    lo_primitive_property = lo_complex_type->get_primitive_property( 'PROD_AVAILY_IANATIME_ZONE' ).
    lo_primitive_property->set_edm_name( 'ProdAvailyIANATimeZone' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 64 ) ##NUMBER_OK.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'PROD_AVAILY_TME_ZN_IANACOD' ).
    lo_primitive_property->set_edm_name( 'ProdAvailyTmeZnIANACode' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 4 ) ##NUMBER_OK.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'PRODUCT_AVAILABILITY_TIME' ).
    lo_primitive_property->set_edm_name( 'ProductAvailabilityTimeZone' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 6 ) ##NUMBER_OK.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'PRODUCT_AVAILABILITY_UTCDA' ).
    lo_primitive_property->set_edm_name( 'ProductAvailabilityUTCDateTime' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

  ENDMETHOD.


  METHOD def_d_availy_detm_availy_tme_s.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_complex_type        TYPE REF TO /iwbep/if_v4_pm_cplx_type,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_complex_type = mo_model->create_complex_type_by_struct(
                                    iv_complex_type_name      = 'D_AVAILY_DETM_AVAILY_TME_S'
                                    is_structure              = VALUE tys_d_availy_detm_availy_tme_s( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_complex_type->set_edm_name( 'D_AvailyDetmAvailyTmeSersR' ) ##NO_TEXT.
    lo_complex_type->create_complex_prop_for_vcs( 'VALUE_CONTROLS' ).


    lo_primitive_property = lo_complex_type->get_primitive_property( 'AVAILABLE_QUANTITY_IN_BASE' ).
    lo_primitive_property->set_edm_name( 'AvailableQuantityInBaseUnit' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Decimal' ) ##NO_TEXT.
    lo_primitive_property->set_precision( 15 ) ##NUMBER_OK.
    lo_primitive_property->set_scale( 3 ) ##NUMBER_OK.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'BASE_UNIT' ).
    lo_primitive_property->set_edm_name( 'BaseUnit' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 3 ) ##NUMBER_OK.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'BASE_UNIT_ISOCODE' ).
    lo_primitive_property->set_edm_name( 'BaseUnitISOCode' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 3 ) ##NUMBER_OK.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'PROD_AVAILY_PERD_END_IANAT' ).
    lo_primitive_property->set_edm_name( 'ProdAvailyPerdEndIANATmzn' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 64 ) ##NUMBER_OK.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'PROD_AVAILY_PERD_END_TIME' ).
    lo_primitive_property->set_edm_name( 'ProdAvailyPerdEndTimeZone' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 6 ) ##NUMBER_OK.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'PROD_AVAILY_PERD_END_TMZN' ).
    lo_primitive_property->set_edm_name( 'ProdAvailyPerdEndTmznIANACode' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 4 ) ##NUMBER_OK.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'PROD_AVAILY_PERD_END_UTCDT' ).
    lo_primitive_property->set_edm_name( 'ProdAvailyPerdEndUTCDteTme' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

    lo_primitive_property = lo_complex_type->get_primitive_property( 'PROD_AVAILY_PERD_STRT_IANA' ).
    lo_primitive_property->set_edm_name( 'ProdAvailyPerdStrtIANATmzn' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 64 ) ##NUMBER_OK.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'PROD_AVAILY_PERD_STRT_TIME' ).
    lo_primitive_property->set_edm_name( 'ProdAvailyPerdStrtTimeZone' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 6 ) ##NUMBER_OK.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'PROD_AVAILY_PERD_STRT_TMZN' ).
    lo_primitive_property->set_edm_name( 'ProdAvailyPerdStrtTmznIANACode' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 4 ) ##NUMBER_OK.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'PROD_AVAILY_PERD_STRT_UTCD' ).
    lo_primitive_property->set_edm_name( 'ProdAvailyPerdStrtUTCDteTme' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'DateTimeOffset' ) ##NO_TEXT.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

  ENDMETHOD.


  METHOD def_d_detm_availy_charc_value.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_complex_type        TYPE REF TO /iwbep/if_v4_pm_cplx_type,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_complex_type = mo_model->create_complex_type_by_struct(
                                    iv_complex_type_name      = 'D_DETM_AVAILY_CHARC_VALUE'
                                    is_structure              = VALUE tys_d_detm_availy_charc_value( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_complex_type->set_edm_name( 'D_DetmAvailyCharcValueP' ) ##NO_TEXT.


    lo_primitive_property = lo_complex_type->get_primitive_property( 'CHARC_CATALOG_CHARACTERIST' ).
    lo_primitive_property->set_edm_name( 'CharcCatalogCharacteristicName' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 70 ) ##NUMBER_OK.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'CHARC_CATALOG_CHARC_VALUE' ).
    lo_primitive_property->set_edm_name( 'CharcCatalogCharcValue' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 40 ) ##NUMBER_OK.

  ENDMETHOD.


  METHOD def_d_detm_availy_doc_attribut.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_complex_type        TYPE REF TO /iwbep/if_v4_pm_cplx_type,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_complex_type = mo_model->create_complex_type_by_struct(
                                    iv_complex_type_name      = 'D_DETM_AVAILY_DOC_ATTRIBUT'
                                    is_structure              = VALUE tys_d_detm_availy_doc_attribut( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_complex_type->set_edm_name( 'D_DetmAvailyDocAttributeP' ) ##NO_TEXT.


    lo_primitive_property = lo_complex_type->get_primitive_property( 'ATPRELEVANT_DOCUMENT_PURPO' ).
    lo_primitive_property->set_edm_name( 'ATPRelevantDocumentPurpose' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_max_length( 4 ) ##NUMBER_OK.

    lo_complex_property = lo_complex_type->create_complex_property( 'CHARACTERISTICS' ).
    lo_complex_property->set_edm_name( '_Characteristics' ) ##NO_TEXT.
    lo_complex_property->set_complex_type( 'D_DETM_AVAILY_CHARC_VALUE' ).
    lo_complex_property->set_is_collection( ).

  ENDMETHOD.


  METHOD def_sap_message.

    DATA:
      lo_complex_property    TYPE REF TO /iwbep/if_v4_pm_cplx_prop,
      lo_complex_type        TYPE REF TO /iwbep/if_v4_pm_cplx_type,
      lo_navigation_property TYPE REF TO /iwbep/if_v4_pm_nav_prop,
      lo_primitive_property  TYPE REF TO /iwbep/if_v4_pm_prim_prop.


    lo_complex_type = mo_model->create_complex_type_by_struct(
                                    iv_complex_type_name      = 'SAP_MESSAGE'
                                    is_structure              = VALUE tys_sap_message( )
                                    iv_do_gen_prim_props         = abap_true
                                    iv_do_gen_prim_prop_colls    = abap_true
                                    iv_do_add_conv_to_prim_props = abap_true ).

    lo_complex_type->set_edm_name( 'SAP__Message' ) ##NO_TEXT.
    lo_complex_type->create_complex_prop_for_vcs( 'VALUE_CONTROLS' ).


    lo_primitive_property = lo_complex_type->get_primitive_property( 'CODE' ).
    lo_primitive_property->set_edm_name( 'code' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'MESSAGE' ).
    lo_primitive_property->set_edm_name( 'message' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'TARGET' ).
    lo_primitive_property->set_edm_name( 'target' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

    lo_primitive_property = lo_complex_type->get_primitive_property( 'ADDITIONAL_TARGETS' ).
    lo_primitive_property->set_edm_name( 'additionalTargets' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_is_collection( ).

    lo_primitive_property = lo_complex_type->get_primitive_property( 'TRANSITION' ).
    lo_primitive_property->set_edm_name( 'transition' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Boolean' ) ##NO_TEXT.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'NUMERIC_SEVERITY' ).
    lo_primitive_property->set_edm_name( 'numericSeverity' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'Byte' ) ##NO_TEXT.

    lo_primitive_property = lo_complex_type->get_primitive_property( 'LONGTEXT_URL' ).
    lo_primitive_property->set_edm_name( 'longtextUrl' ) ##NO_TEXT.
    lo_primitive_property->set_edm_type( 'String' ) ##NO_TEXT.
    lo_primitive_property->set_is_nullable( ).
    lo_primitive_property->create_vcs_value_control( ).

  ENDMETHOD.
ENDCLASS.
