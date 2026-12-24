
CLASS zncl_pa_test_ib2_proxy DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

ENDCLASS.



CLASS ZNCL_PA_TEST_IB2_PROXY IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

    DATA lo_http_client TYPE REF TO if_web_http_client.

    out->write( 'ARBA N2 - DIAGNOSTICO C1' ).
    out->write( |Sistema: { sy-sysid }/{ sy-mandt }| ).
    out->write( 'Comparacion mayusculas / minusculas' ).
    out->write( 'MODO: SIN ESCRITURA' ).
    out->write( '--------------------------------' ).

    TRY.

        " Conexion utilizada por el programa productivo

        DATA(lo_destination) =
          cl_http_destination_provider=>create_by_comm_arrangement(
            comm_scenario  = 'ZNCS_PA_BP_OUT'
            comm_system_id = 'Z_PADRON_SELF_API'
            service_id     = 'ZNPA_BP_REST'
          ).

        lo_http_client =
          cl_web_http_client_manager=>create_by_http_destination(
            lo_destination
          ).

        out->write( 'HTTP CLIENT: OK' ).

        "===========================================
        " PRUEBA 1 - MAYUSCULAS
        "===========================================

        TRY.

            out->write( 'PRUEBA 1: ZSCM_ARBA_N2_BP' ).

            DATA(lo_proxy_upper) =
              /iwbep/cl_cp_factory_remote=>create_v2_remote_proxy(
                is_proxy_model_key = VALUE #(
                  repository_id       = 'DEFAULT'
                  proxy_model_id      = 'ZSCM_ARBA_N2_BP'
                  proxy_model_version = '0001'
                )
                io_http_client           = lo_http_client
                iv_relative_service_root = '/'
              ).

            DATA(lo_request_upper) =
              lo_proxy_upper->create_resource_for_entity_set(
                'A_CUSTOMER_TAX_GROUPING'
              )->create_request_for_read( ).

            out->write( 'MAYUSCULAS: OK' ).

          CATCH cx_root INTO DATA(lx_upper).

            out->write( 'MAYUSCULAS: ERROR' ).
            out->write( lx_upper->get_text( ) ).
            out->write( lx_upper->get_longtext( ) ).

        ENDTRY.

        out->write( '--------------------------------' ).

        "===========================================
        " PRUEBA 2 - MINUSCULAS
        "===========================================

        TRY.

            out->write( 'PRUEBA 2: zscm_arba_n2_bp' ).

            DATA(lo_proxy_lower) =
              /iwbep/cl_cp_factory_remote=>create_v2_remote_proxy(
                is_proxy_model_key = VALUE #(
                  repository_id       = 'DEFAULT'
                  proxy_model_id      = 'zscm_arba_n2_bp'
                  proxy_model_version = '0001'
                )
                io_http_client           = lo_http_client
                iv_relative_service_root = '/'
              ).

            DATA(lo_request_lower) =
              lo_proxy_lower->create_resource_for_entity_set(
                'A_CUSTOMER_TAX_GROUPING'
              )->create_request_for_read( ).

            out->write( 'MINUSCULAS: OK' ).

          CATCH cx_root INTO DATA(lx_lower).

            out->write( 'MINUSCULAS: ERROR' ).
            out->write( lx_lower->get_text( ) ).
            out->write( lx_lower->get_longtext( ) ).

        ENDTRY.

      CATCH cx_root INTO DATA(lx_general).

        out->write( 'ERROR DE CONEXION' ).
        out->write( lx_general->get_text( ) ).
        out->write( lx_general->get_longtext( ) ).

    ENDTRY.

    IF lo_http_client IS BOUND.

      TRY.

          lo_http_client->close( ).

        CATCH cx_web_http_client_error
          INTO DATA(lx_close).

          out->write(
            |Aviso cierre HTTP: { lx_close->get_text( ) }|
          ).

      ENDTRY.

    ENDIF.

    out->write( '--------------------------------' ).
    out->write( 'FIN DIAGNOSTICO C1' ).

  ENDMETHOD.
ENDCLASS.
