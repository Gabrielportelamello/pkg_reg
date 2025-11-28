create or replace package body PKG_REG_AUXILIARES as

  vVigenciaContabEvcon date;

  function Fun_Comp_Mensalidade(p_DataInicio in Date , p_DataFim in Date, p_cceconf in varchar2, p_TipoPag  in varchar2 default null, p_IdPaga in number default null, p_Quadro in varchar2 default null) return typ_tb_ctb_ce_composicao pipelined as

    v_dados              typ_ctb_ce_composicao;
    v_cposppcng          varchar2(1);
    v_cconceitoplanocont varchar2(1);
  begin
    v_cposppcng           := nvl(parametro_string('C_POS_PPCNG'),'P');
    v_cconceitoplanocont  := nvl(parametro_string('CCONCEITO_PLANO_CONT'),'C');

    for mensalidades in (select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro is null
                            and hsspaga.dinicpaga >= p_DataInicio
                            and hsspaga.dinicpaga < p_DataFim + 1
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '0'
                            and hsspaga.dinicpaga >= p_DataInicio
                            and hsspaga.dinicpaga < p_DataFim + 1
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                     and ((hsspaga.cpagopaga = 'N')   or (hsspaga.cpagopaga = 'S' and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) > p_DataFim))
                     and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                     and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                     and ((hsspaga.dparcpaga is null) or (hsspaga.dparcpaga > p_DataFim))
                     and ((hsspaga.cflagpaga <> 'P')  or (hsspaga.cflagpaga = 'P' and hsspaga.dgerapaga < p_DataFim+1))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '1'
                            and hsspaga.dinicpaga >= p_DataInicio
                            and hsspaga.dinicpaga < p_DataFim + 1
                            and exists (select hssduspg.nnumepaga
                                          from hssduspg
                                        where nnumepaga = hsspaga.nnumepaga
                                          and decode(hssduspg.ctipoduspg,'M',hssduspg.dfinaduspg,hsspaga.dinicpaga) > p_DataFim)
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                            and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                            and (hsspaga.cflagpaga <> 'P')
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '2'
                            and hsspaga.dinicpaga > p_DataFim
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and ((hsspaga.cpagopaga = 'S') and (decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim + 1))
                            and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                            and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                            and ((hsspaga.dparcpaga is null) or (hsspaga.dparcpaga > p_DataFim))
                            and ((hsspaga.cflagpaga <> 'P') or (hsspaga.cflagpaga = 'P' and hsspaga.dgerapaga < p_DataFim + 1))
                         union all
                         select nnumepaga from (select hsspaga.nnumepaga
                                                  from hsspaga
                                                 where p_Quadro = '3'
                                                   and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                                                   and ((hsspaga.cpagopaga = 'N') or
                                                        (hsspaga.cpagopaga = 'S' and dinicpaga < p_DataFim + 1 and (decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) > p_DataFim or
                                                                                                                    decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim + 1 and decode(p_cceconf,'8',nvl(dinicpaga,dgerapaga),'9',dgerapaga,'10',dgerapaga) > p_DataFim)))
                                                   and decode(p_cceconf,'8',nvl(dinicpaga,dgerapaga),'9',dgerapaga,'10',dgerapaga) < p_DataFim + 1
                                                   and dgerapaga < p_DataFim + 1
                                                   and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                                                   and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                                                   and ((hsspaga.dparcpaga is null) or (hsspaga.dparcpaga > p_DataFim))
                                                   and ((hsspaga.cflagpaga <> 'P') or
                                                        (hsspaga.cflagpaga = 'P' and hsspaga.dgerapaga < p_DataFim + 1 ))
                                                 union
                                                select hsspaga.nnumepaga
                                                  from hsspaga
                                                 where p_Quadro = '3'
                                                   and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                                                   and exists (select hssduspg.nnumepaga
                                                                 from hssduspg
                                                                where nnumepaga = hsspaga.nnumepaga
                                                                  and hssduspg.ctipoduspg in ('M','R','P','A')
                                                                  and dinicduspg <> dinicpaga
                                                                  and ((hsspaga.cpagopaga = 'N' and dinicduspg < p_DataFim + 1 ) or
                                                                       (hsspaga.cpagopaga = 'S' and dinicpaga < p_DataFim + 1 and (decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) > p_DataFim or
                                                                                                                                   decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim + 1 and dinicduspg > p_DataFim))))
                                                   and decode(p_cceconf,'8',nvl(dinicpaga,dgerapaga),'9',dgerapaga,'10',dgerapaga) < p_DataFim + 1
                                                   and dgerapaga < p_DataFim + 1
                                                   and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                                                   and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                                                   and ((hsspaga.dparcpaga is null) or (hsspaga.dparcpaga > p_DataFim))
                                                   and ((hsspaga.cflagpaga <> 'P') or
                                                       ((hsspaga.cflagpaga = 'P') and (hsspaga.dgerapaga < p_DataFim + 1) )))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '4'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) >= p_DataInicio
                            and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim + 1
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '6'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and hsspaga.dinicpaga >= p_DataInicio
                            and hsspaga.dinicpaga < p_DataFim + 1
                            and hsspaga.cflagpaga <> 'P'
                            and hsspaga.corigpaga <> 'D'
                            and nvl(hsspaga.dcancpaga,hsspaga.dinicpaga) >= hsspaga.dinicpaga
                            and nvl(hsspaga.dinatpaga,hsspaga.dinicpaga) >= hsspaga.dinicpaga
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '7'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select nnumepaga
                                          from hssduspg
                                         where hssduspg.nnumepaga = hsspaga.nnumepaga
                                           and decode(hssduspg.ctipoduspg,'M',dinicduspg,decode(p_cceconf,'8',dinicpaga,'9',dinicpaga,dinicpaga)) >= p_DataInicio
                                           and decode(hssduspg.ctipoduspg,'M',dinicduspg,decode(p_cceconf,'8',dinicpaga,'9',dinicpaga,dinicpaga)) < p_DataFim + 1
                                           and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga >= decode(hssduspg.ctipoduspg,'M',dinicduspg,decode(p_cceconf,'8',dinicpaga,'9',dinicpaga,dinicpaga))))
                                           and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga >= decode(hssduspg.ctipoduspg,'M',dinicduspg,decode(p_cceconf,'8',dinicpaga,'9',dinicpaga,dinicpaga)))))
                            and hsspaga.cflagpaga <> 'P'
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '8'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and hsspaga.dcancpaga >= p_DataInicio
                            and hsspaga.dcancpaga < p_DataFim + 1
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '9'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and hsspaga.dinatpaga >= p_DataInicio
                            and hsspaga.dinatpaga < p_DataFim + 1
                          union all
                         select hsspaga.nnumepaga
                           from hsspaga, hssremi
                          where p_Quadro = '10'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and hsspaga.dinicpaga >= p_DataInicio
                            and hsspaga.dinicpaga < p_DataFim + 1
                            and hsspaga.cflagpaga <> 'P'
                            and hsspaga.corigpaga <> 'D'
                            and nvl(hsspaga.dcancpaga,hsspaga.dinicpaga) >= hsspaga.dinicpaga
                            and nvl(hsspaga.dinatpaga,hsspaga.dinicpaga) >= hsspaga.dinicpaga
                            and hsspaga.nnumetitu = hssremi.nnumetitu)
                           loop

      --Mensalidade
      for reg in  (select hsspaga.nnumepaga,  hsspaga.dcredpaga data_credito,       hsspaga.nvencpaga, hsspaga.nvmenpaga,
                          hsspaga.cflagpaga,  hsspaga.cpagopaga, hsspaga.ccomppaga, hsspaga.dcancpaga, hsspaga.dinatpaga, hsspaga.dparcpaga,
                          hsspaga.dpagapaga,  hsspaga.dvencpaga, hsspaga.ndocupaga, hsspaga.dgerapaga, hsspaga.ccintpaga, hsspaga.nutitusua,
                          hsspaga.dcredpaga,  hsspaga.dinicpaga, hsspaga.dfinapaga, hsspaga.nnumeusua, hsspaga.nnumesetor, hsspaga.nenvilopg,
                          hssusupg.nnumeusua id_usuario,
                          hssusua.ntituusua id_titular,
                          hssplan.nnumeplan, hssplan.clei_plan, hssplan.ccobeplan, hssplan.ccodiplan,
                          hssplan.cdescplan, hssplan.cmodaplan, hssplan.cans_plan,
                          nvl(hssduspg.nvaloduspg,0) valor,hssduspg.ctipoduspg,
                          decode(hssduspg.ctipoduspg,'M',hssduspg.dinicduspg,decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),'7',trunc(hsspaga.dgerapaga),'8',hsspaga.dinicpaga,'9',hsspaga.dinicpaga,hsspaga.dinicpaga)) data_inicial,
                          decode(hssduspg.ctipoduspg,'M',hssduspg.dfinaduspg,decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),'7',trunc(hsspaga.dgerapaga),'8',hsspaga.dinicpaga,'9',hsspaga.dinicpaga,'10',hsspaga.dinicpaga,hsspaga.dfinapaga)) data_final,
                          nvl(hssduspg.norippaga,hssusupg.norippaga) id_original,
                          hsstitu.csitutitu,  hsstitu.dconttitu,  hsstitu.nnumetitu, hsstitu.dsitutitu,
                          hsstitu.nnumeconge, hsspaga.nnumeestab, hsstitu.nnumeempr, hsstitu.dvigetitu, hsstitu.cans_titu,
                          decode(nvl(hsstitu.cbenetitu,'1'),'1','B','2','B','3','C','5','5','6','F') cbenetitu, hsstitu.cbenetitu natureza_beneficiario, hsstitu.cnatutitu,
                          case when v_cconceitoplanocont = 'C' then
                                 decode(hsstitu.nnumeempr,null,'PF',decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                               when v_cconceitoplanocont = 'P' then
                                 decode(hsstitu.nnumeempr,null,decode(cnatutitu,'3','PJ','4','PJ','PF'),decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                          end tipo_pessoa,
                          nvl(hssconge.cctb_conge,'S') cctb_conge,
                          hsslopg.nnumelopg, hsslopg.cctb_lopg, hsslopg.nnumecont,
                          decode(p_cceconf,'8',nvl(hsspaga.dinicpaga,hsspaga.dgerapaga),'9',hsspaga.dgerapaga,'10',hsspaga.dgerapaga) competencia_base,
                          decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),'7',trunc(hsspaga.dgerapaga),hsspaga.dinicpaga) competencia_base_rn314,
                          case when ((v_cposppcng = 'R') and hssplan.cmodaplan = '2') or (v_cposppcng = 'T') then 20 else 1 end sequencia,
                          0 id, 'S' contabiliza, ' ' despesa, ' ' rede, ' ' tipo_despesa,
                          'Mensalidade/Contribuição Saúde' descricao,'USUPG' tipo_dado,
                          to_number(NULL) id_guia, to_number(NULL) id_conta, to_number(NULL) nnparpacon, to_date(null) data_conta, to_number(null) id_prestador,
                          to_number(null) nnumeadpr, 'A' ctrectxmen, 'S' base_iss_faturamento
                     from hsspaga, hssusupg, hssusua, hssplan, hssduspg, hsstitu, hssconge, hsslopg
                    where hsspaga.nnumepaga   = mensalidades.nnumepaga
                      and hsspaga.nnumepaga   = hssusupg.nnumepaga
                      and hssusupg.nnumeusua  = hssusua.nnumeusua
                      and hssusupg.nnumeplan  = hssplan.nnumeplan
                      and hssusupg.nnumepaga  = hssduspg.nnumepaga
                      and hssusupg.nnumeusua  = hssduspg.nnumeusua
                      and hssduspg.ctipoduspg = 'M'
                     and hsspaga.nnumelopg = hsslopg.nnumelopg
                     and hsslopg.cctb_lopg   = 'S'
                      and hsspaga.nnumetitu   = hsstitu.nnumetitu
                      and hsstitu.nnumeconge  = hssconge.nnumeconge(+)) loop

        if reg.cctb_conge = 'S' then
          v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
          v_dados.SEQUENCIA              := reg.SEQUENCIA;
          v_dados.ID                     := reg.ID;
          v_dados.CONTABILIZA            := reg.CONTABILIZA;
          v_dados.DESPESA                := reg.DESPESA;
          v_dados.REDE                   := reg.REDE;
          v_dados.TIPO_DESPESA           := reg.TIPO_DESPESA;
          v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
          v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
          v_dados.CCODIPLAN              := reg.CCODIPLAN;
          v_dados.CDESCPLAN              := reg.CDESCPLAN;
          v_dados.NNUMETITU              := reg.NNUMETITU;
          v_dados.TIPO_PESSOA            := reg.TIPO_PESSOA;
          v_dados.CBENETITU              := reg.CBENETITU;
          v_dados.NATUREZA_BENEFICIARIO  := reg.NATUREZA_BENEFICIARIO;
          v_dados.CNATUTITU              := reg.CNATUTITU;
          v_dados.CMODAPLAN              := reg.CMODAPLAN;
          v_dados.VALOR                  := reg.VALOR;
          v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
          v_dados.DATA_FINAL             := reg.DATA_FINAL;
          v_dados.DATA_CREDITO           := reg.DATA_CREDITO;
          v_dados.ID_USUARIO             := reg.ID_USUARIO;
          v_dados.ID_TITULAR             := reg.ID_TITULAR;
          v_dados.NUTITUSUA              := reg.NUTITUSUA;
          v_dados.ID_ORIGINAL            := reg.ID_ORIGINAL;
          v_dados.DESCRICAO              := reg.DESCRICAO;
          v_dados.TIPO_DADO              := reg.TIPO_DADO;
          v_dados.COMPETENCIA_BASE_RN314 := reg.COMPETENCIA_BASE_RN314;
          v_dados.ID_GUIA                := reg.ID_GUIA;
          v_dados.ID_CONTA               := reg.ID_CONTA;
          v_dados.NNPARPACON             := reg.NNPARPACON;
          v_dados.DATA_CONTA             := reg.DATA_CONTA;
          v_dados.ID_PRESTADOR           := reg.ID_PRESTADOR;
          v_dados.NNUMEADPR              := reg.NNUMEADPR;
          v_dados.CTRECTXMEN             := reg.CTRECTXMEN;
          v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
          v_dados.BASE_ISS_FATURAMENTO   := reg.BASE_ISS_FATURAMENTO;
          v_dados.CCTB_CONGE             := reg.CCTB_CONGE;
          v_dados.CCTB_LOPG              := reg.CCTB_LOPG;
          v_dados.NNUMECONT              := reg.NNUMECONT;
          v_dados.CFLAGPAGA              := reg.CFLAGPAGA;
          v_dados.CPAGOPAGA              := reg.CPAGOPAGA;
          v_dados.CCOMPPAGA              := reg.CCOMPPAGA;
          v_dados.CSITUTITU              := reg.CSITUTITU;
          v_dados.CANS_PLAN              := reg.CANS_PLAN;
          v_dados.CCINTPAGA              := reg.CCINTPAGA;
          v_dados.CTIPODUSPG             := reg.CTIPODUSPG;
          v_dados.DCANCPAGA              := reg.DCANCPAGA;
          v_dados.DINATPAGA              := reg.DINATPAGA;
          v_dados.DPARCPAGA              := reg.DPARCPAGA;
          v_dados.DGERAPAGA              := reg.DGERAPAGA;
          v_dados.DPAGAPAGA              := reg.DPAGAPAGA;
          v_dados.DVENCPAGA              := reg.DVENCPAGA;
          v_dados.DCONTTITU              := reg.DCONTTITU;
          v_dados.DCREDPAGA              := reg.DCREDPAGA;
          v_dados.DSITUTITU              := reg.DSITUTITU;
          v_dados.COMPETENCIA_BASE       := reg.COMPETENCIA_BASE;
          v_dados.DINICPAGA              := reg.DINICPAGA;
          v_dados.DFINAPAGA              := reg.DFINAPAGA;
          v_dados.DVIGETITU              := reg.DVIGETITU;
          v_dados.NNUMESETOR             := reg.NNUMESETOR;
          v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
          v_dados.NNUMELOPG              := reg.NNUMELOPG;
          v_dados.NNUMECONGE             := reg.NNUMECONGE;
          v_dados.NNUMEESTAB             := reg.NNUMEESTAB;
          v_dados.NENVILOPG              := reg.NENVILOPG;
          v_dados.NNUMEUSUA              := reg.NNUMEUSUA;
          v_dados.NNUMEEMPR              := reg.NNUMEEMPR;
          v_dados.NVENCPAGA              := reg.NVENCPAGA;
          v_dados.NVMENPAGA              := reg.NVMENPAGA;
          v_dados.CANS_TITU              := reg.CANS_TITU;
          pipe row (v_dados);
        end if;
      end loop;

      --Mensalidade Retroativa
      for reg in (select hsspaga.nnumepaga,dcredpaga data_credito,                hsspaga.nvencpaga, hsspaga.nvmenpaga,
                         hsspaga.cflagpaga, hsspaga.cpagopaga, hsspaga.ccomppaga, hsspaga.dcancpaga, hsspaga.dinatpaga, hsspaga.dparcpaga,
                         hsspaga.dpagapaga, hsspaga.dvencpaga, hsspaga.ndocupaga, hsspaga.dgerapaga, hsspaga.ccintpaga, hsspaga.NUTITUSUA,
                         hsspaga.dcredpaga, hsspaga.dinicpaga, hsspaga.dfinapaga, hsspaga.nnumeusua, hsspaga.nnumesetor,hsspaga.nenvilopg,
                         hssusupg.nnumeusua id_usuario,
                         hssusua.ntituusua id_titular,
                         hssplan.nnumeplan, hssplan.clei_plan, hssplan.ccobeplan, hssplan.ccodiplan,
                         hssplan.cdescplan, hssplan.cmodaplan, hssplan.cans_plan,
                         sum(nvl(hssduspg.nvaloduspg,0)) valor, hssduspg.ctipoduspg,
                         decode(hssduspg.ctipoduspg,'M',hssduspg.dinicduspg,decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),'7',trunc(hsspaga.dgerapaga),'8',hsspaga.dinicpaga,'9',hsspaga.dinicpaga,hsspaga.dinicpaga)) data_inicial,
                         decode(hssduspg.ctipoduspg,'M',hssduspg.dfinaduspg,decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),'7',trunc(hsspaga.dgerapaga),'8',hsspaga.dinicpaga,'9',hsspaga.dinicpaga,'10',hsspaga.dinicpaga,hsspaga.dfinapaga)) data_final,
                         nvl(hssduspg.norippaga,hssusupg.norippaga) id_original,
                         hsstitu.csitutitu,  hsstitu.dconttitu, hsstitu.nnumetitu,  hsstitu.dsitutitu,
                         hsstitu.nnumeconge, hsspaga.nnumeestab, hsstitu.nnumeempr, hsstitu.dvigetitu, hsstitu.cans_titu,
                         decode(nvl(hsstitu.cbenetitu,'1'),'1','B','2','B','3','C','5','5','6','F') cbenetitu, hsstitu.cbenetitu natureza_beneficiario, hsstitu.cnatutitu,
                         case when v_cconceitoplanocont = 'C' then
                                decode(hsstitu.nnumeempr,null,'PF',decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                              when v_cconceitoplanocont = 'P' then
                                decode(hsstitu.nnumeempr,null,decode(cnatutitu,'3','PJ','4','PJ','PF'),decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                         end tipo_pessoa,
                         nvl(hssconge.cctb_conge,'S') cctb_conge,
                         hsslopg.nnumelopg, nvl(hsslopg.cctb_lopg,'S') cctb_lopg,hsslopg.nnumecont,
                         decode(p_cceconf,'8',nvl(hsspaga.dinicpaga,hsspaga.dgerapaga),'9',hsspaga.dgerapaga,'10',hsspaga.dgerapaga) competencia_base,
                         decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),'7',trunc(hsspaga.dgerapaga),hsspaga.dinicpaga) competencia_base_rn314,
                         case when ((v_cposppcng = 'R') and hssplan.cmodaplan = '2') or (v_cposppcng = 'T') then 20 else 1 end sequencia,
                         0 id, 'S' contabiliza, ' ' despesa, ' ' rede, ' ' tipo_despesa,
                         'Reajuste Retroativo' descricao,'USUPG' tipo_dado,
                         to_number(NULL) id_guia, to_number(NULL) id_conta, to_number(NULL) nnparpacon, to_date(null) data_conta, to_number(null) id_prestador,
                         to_number(null) nnumeadpr, 'A' ctrectxmen, 'S' base_iss_faturamento
                    from hsspaga, hssusupg, hssusua, hssplan, hssduspg, hsstitu, hssconge, hsslopg
                   where hsspaga.nnumepaga   = mensalidades.nnumepaga
                     and hsspaga.nnumepaga   = hssusupg.nnumepaga
                     and hssusupg.nnumeusua  = hssusua.nnumeusua
                     and hssusupg.nnumeplan  = hssplan.nnumeplan
                     and hssusupg.nnumepaga  = hssduspg.nnumepaga
                     and hssusupg.nnumeusua  = hssduspg.nnumeusua
                     and hssduspg.ctipoduspg = 'R'
                     and hsspaga.nnumelopg   = hsslopg.nnumelopg
                     and hsslopg.cctb_lopg   = 'S'
                     and hsspaga.nnumetitu   = hsstitu.nnumetitu
                     and hsstitu.nnumeconge = hssconge.nnumeconge(+)
                   group by hsspaga.nnumepaga,dcredpaga, hsspaga.nvencpaga, hsspaga.nvmenpaga,
                            hsspaga.cflagpaga, hsspaga.cpagopaga, hsspaga.ccomppaga, hsspaga.dcancpaga, hsspaga.dinatpaga, hsspaga.dparcpaga,
                            hsspaga.dpagapaga, hsspaga.dvencpaga, hsspaga.ndocupaga, hsspaga.dgerapaga, hsspaga.ccintpaga, hsspaga.NUTITUSUA,
                            hsspaga.dcredpaga, hsspaga.dinicpaga, hsspaga.dfinapaga, hsspaga.nnumeusua, hsspaga.nnumesetor,hsspaga.nenvilopg,
                            hssusupg.nnumeusua,
                            hssusua.ntituusua,
                            hssplan.nnumeplan, hssplan.clei_plan, hssplan.ccobeplan, hssplan.ccodiplan,
                            hssplan.cdescplan, hssplan.cmodaplan, hssplan.cans_plan,
                            hssduspg.ctipoduspg,
                            decode(hssduspg.ctipoduspg,'M',hssduspg.dinicduspg,decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),'7',trunc(hsspaga.dgerapaga),'8',hsspaga.dinicpaga,'9',hsspaga.dinicpaga,hsspaga.dinicpaga)),
                            decode(hssduspg.ctipoduspg,'M',hssduspg.dfinaduspg,decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),'7',trunc(hsspaga.dgerapaga),'8',hsspaga.dinicpaga,'9',hsspaga.dinicpaga,'10',hsspaga.dinicpaga,hsspaga.dfinapaga)),
                            nvl(hssduspg.norippaga,hssusupg.norippaga),
                            hsstitu.csitutitu,  hsstitu.dconttitu, hsstitu.nnumetitu,  hsstitu.dsitutitu,
                            hsstitu.nnumeconge, hsspaga.nnumeestab, hsstitu.nnumeempr, hsstitu.dvigetitu, hsstitu.cans_titu,
                            decode(nvl(hsstitu.cbenetitu,'1'),'1','B','2','B','3','C','5','5','6','F'), hsstitu.cbenetitu, hsstitu.cnatutitu,
                            case when v_cconceitoplanocont = 'C' then
                                   decode(hsstitu.nnumeempr,null,'PF',decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                                 when v_cconceitoplanocont = 'P' then
                                   decode(hsstitu.nnumeempr,null,decode(cnatutitu,'3','PJ','4','PJ','PF'),decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                            end,
                            nvl(hssconge.cctb_conge,'S'),
                            hsslopg.nnumelopg, nvl(hsslopg.cctb_lopg,'S'),hsslopg.nnumecont,
                            decode(p_cceconf,'8',nvl(hsspaga.dinicpaga,hsspaga.dgerapaga),'9',hsspaga.dgerapaga,'10',hsspaga.dgerapaga),
                            decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),'7',trunc(hsspaga.dgerapaga),hsspaga.dinicpaga),
                            case when ((v_cposppcng = 'R') and hssplan.cmodaplan = '2') or (v_cposppcng = 'T') then 20 else 1 end,
                            0, 'S', ' ', ' ', ' ',
                            'Reajuste Retroativo','USUPG',
                            to_number(NULL), to_number(NULL), to_number(NULL), to_date(null), to_number(null),
                            to_number(null), 'A', 'S') loop

        if (reg.cctb_conge = 'S') and (p_Quadro <> '7' or reg.valor > 0) then
          v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
          v_dados.SEQUENCIA              := reg.SEQUENCIA;
          v_dados.ID                     := reg.ID;
          v_dados.CONTABILIZA            := reg.CONTABILIZA;
          v_dados.DESPESA                := reg.DESPESA;
          v_dados.REDE                   := reg.REDE;
          v_dados.TIPO_DESPESA           := reg.TIPO_DESPESA;
          v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
          v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
          v_dados.CCODIPLAN              := reg.CCODIPLAN;
          v_dados.CDESCPLAN              := reg.CDESCPLAN;
          v_dados.NNUMETITU              := reg.NNUMETITU;
          v_dados.TIPO_PESSOA            := reg.TIPO_PESSOA;
          v_dados.CBENETITU              := reg.CBENETITU;
          v_dados.NATUREZA_BENEFICIARIO  := reg.NATUREZA_BENEFICIARIO;
          v_dados.CNATUTITU              := reg.CNATUTITU;
          v_dados.CMODAPLAN              := reg.CMODAPLAN;
          v_dados.VALOR                  := reg.VALOR;
          v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
          v_dados.DATA_FINAL             := reg.DATA_FINAL;
          v_dados.DATA_CREDITO           := reg.DATA_CREDITO;
          v_dados.ID_USUARIO             := reg.ID_USUARIO;
          v_dados.ID_TITULAR             := reg.ID_TITULAR;
          v_dados.NUTITUSUA              := reg.NUTITUSUA;
          v_dados.ID_ORIGINAL            := reg.ID_ORIGINAL;
          v_dados.DESCRICAO              := reg.DESCRICAO;
          v_dados.TIPO_DADO              := reg.TIPO_DADO;
          v_dados.COMPETENCIA_BASE_RN314 := reg.COMPETENCIA_BASE_RN314;
          v_dados.ID_GUIA                := reg.ID_GUIA;
          v_dados.ID_CONTA               := reg.ID_CONTA;
          v_dados.NNPARPACON             := reg.NNPARPACON;
          v_dados.DATA_CONTA             := reg.DATA_CONTA;
          v_dados.ID_PRESTADOR           := reg.ID_PRESTADOR;
          v_dados.NNUMEADPR              := reg.NNUMEADPR;
          v_dados.CTRECTXMEN             := reg.CTRECTXMEN;
          v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
          v_dados.BASE_ISS_FATURAMENTO   := reg.BASE_ISS_FATURAMENTO;
          v_dados.CCTB_CONGE             := reg.CCTB_CONGE;
          v_dados.CCTB_LOPG              := reg.CCTB_LOPG;
          v_dados.NNUMECONT              := reg.NNUMECONT;
          v_dados.CFLAGPAGA              := reg.CFLAGPAGA;
          v_dados.CPAGOPAGA              := reg.CPAGOPAGA;
          v_dados.CCOMPPAGA              := reg.CCOMPPAGA;
          v_dados.CSITUTITU              := reg.CSITUTITU;
          v_dados.CANS_PLAN              := reg.CANS_PLAN;
          v_dados.CCINTPAGA              := reg.CCINTPAGA;
          v_dados.CTIPODUSPG             := reg.CTIPODUSPG;
          v_dados.DCANCPAGA              := reg.DCANCPAGA;
          v_dados.DINATPAGA              := reg.DINATPAGA;
          v_dados.DPARCPAGA              := reg.DPARCPAGA;
          v_dados.DGERAPAGA              := reg.DGERAPAGA;
          v_dados.DPAGAPAGA              := reg.DPAGAPAGA;
          v_dados.DVENCPAGA              := reg.DVENCPAGA;
          v_dados.DCONTTITU              := reg.DCONTTITU;
          v_dados.DCREDPAGA              := reg.DCREDPAGA;
          v_dados.DSITUTITU              := reg.DSITUTITU;
          v_dados.COMPETENCIA_BASE       := reg.COMPETENCIA_BASE;
          v_dados.DINICPAGA              := reg.DINICPAGA;
          v_dados.DFINAPAGA              := reg.DFINAPAGA;
          v_dados.DVIGETITU              := reg.DVIGETITU;
          v_dados.NNUMESETOR             := reg.NNUMESETOR;
          v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
          v_dados.NNUMELOPG              := reg.NNUMELOPG;
          v_dados.NNUMECONGE             := reg.NNUMECONGE;
          v_dados.NNUMEESTAB             := reg.NNUMEESTAB;
          v_dados.NENVILOPG              := reg.NENVILOPG;
          v_dados.NNUMEUSUA              := reg.NNUMEUSUA;
          v_dados.NNUMEEMPR              := reg.NNUMEEMPR;
          v_dados.NVENCPAGA              := reg.NVENCPAGA;
          v_dados.NVMENPAGA              := reg.NVMENPAGA;
          v_dados.CANS_TITU              := reg.CANS_TITU;
          pipe row (v_dados);
        end if;
      end loop;

      --Pró-Rata
      for reg in (select hsspaga.nnumepaga,  hsspaga.dcredpaga data_credito,       hsspaga.nvencpaga, hsspaga.nvmenpaga,
                         hsspaga.cflagpaga,  hsspaga.cpagopaga, hsspaga.ccomppaga, hsspaga.dcancpaga, hsspaga.dinatpaga, hsspaga.dparcpaga,
                         hsspaga.dpagapaga,  hsspaga.dvencpaga, hsspaga.ndocupaga, hsspaga.dgerapaga, hsspaga.ccintpaga, hsspaga.nutitusua,
                         hsspaga.dcredpaga,  hsspaga.dinicpaga, hsspaga.dfinapaga, hsspaga.nnumeusua, hsspaga.nnumesetor, hsspaga.nenvilopg,
                         hssusupg.nnumeusua id_usuario,
                         hssusua.ntituusua id_titular,
                         hssplan.nnumeplan, hssplan.clei_plan, hssplan.ccobeplan, hssplan.ccodiplan,
                         hssplan.cdescplan, hssplan.cmodaplan, hssplan.cans_plan,
                         nvl(hssduspg.nvaloduspg,0) valor,hssduspg.ctipoduspg,
                         decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),'7',trunc(hsspaga.dgerapaga),'8',hsspaga.dinicpaga,'9',hsspaga.dinicpaga,hsspaga.dinicpaga) data_inicial,
                         decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),'7',trunc(hsspaga.dgerapaga),'8',hsspaga.dinicpaga,'9',hsspaga.dinicpaga,'10',hsspaga.dinicpaga,hsspaga.dfinapaga) data_final,
                         nvl(hssduspg.norippaga,hssusupg.norippaga) id_original,
                         hsstitu.csitutitu,  hsstitu.dconttitu,  hsstitu.nnumetitu, hsstitu.dsitutitu,
                         hsstitu.nnumeconge, hsspaga.nnumeestab, hsstitu.nnumeempr, hsstitu.dvigetitu, hsstitu.cans_titu,
                         decode(nvl(hsstitu.cbenetitu,'1'),'1','B','2','B','3','C','5','5','6','F') cbenetitu, hsstitu.cbenetitu natureza_beneficiario, hsstitu.cnatutitu,
                         case when v_cconceitoplanocont = 'C' then
                                decode(hsstitu.nnumeempr,null,'PF',decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                              when v_cconceitoplanocont = 'P' then
                                decode(hsstitu.nnumeempr,null,decode(cnatutitu,'3','PJ','4','PJ','PF'),decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                         end tipo_pessoa,
                         nvl(hssconge.cctb_conge,'S') cctb_conge,
                         hsslopg.nnumelopg, hsslopg.cctb_lopg,hsslopg.nnumecont,
                         decode(p_cceconf,'8',nvl(dinicpaga,dgerapaga),'9',dgerapaga,'10',dgerapaga) competencia_base,
                         decode(p_cceconf,'6',trunc(dgerapaga),'7',trunc(dgerapaga),dinicpaga) competencia_base_rn314,
                         case when ((v_cposppcng = 'R') and hssplan.cmodaplan = '2') or (v_cposppcng = 'T') then 20 else 1 end sequencia,
                         0 id, 'S' contabiliza, ' ' despesa, ' ' rede, ' ' tipo_despesa,
                         'Pró-Rata' DESCRICAO,'USUPG' tipo_dado,
                         to_number(NULL) id_guia, to_number(NULL) id_conta, to_number(NULL) NNPARPACON, to_date(null) data_conta, to_number(null) id_prestador,
                         to_number(null) nnumeadpr, 'A' ctrectxmen, 'S' base_iss_faturamento
                     from hsspaga, hssusupg, hssusua, hssplan, hssduspg, hsstitu, hssconge, hsslopg
                    where hsspaga.nnumepaga   = mensalidades.nnumepaga
                      and hsspaga.nnumepaga   = hssusupg.nnumepaga
                      and hssusupg.nnumeusua  = hssusua.nnumeusua
                      and hssusupg.nnumeplan  = hssplan.nnumeplan
                      and hssusupg.nnumepaga  = hssduspg.nnumepaga
                      and hssusupg.nnumeusua  = hssduspg.nnumeusua
                      and hssduspg.ctipoduspg = 'P'
                      and hsspaga.nnumelopg   = hsslopg.nnumelopg
                      and hsslopg.cctb_lopg   = 'S'
                      and hsspaga.nnumetitu   = hsstitu.nnumetitu
                      and hsstitu.nnumeconge  = hssconge.nnumeconge(+)) loop

        if (reg.cctb_conge = 'S') and (p_Quadro <> '7' or reg.valor > 0) then
          v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
          v_dados.SEQUENCIA              := reg.SEQUENCIA;
          v_dados.ID                     := reg.ID;
          v_dados.CONTABILIZA            := reg.CONTABILIZA;
          v_dados.DESPESA                := reg.DESPESA;
          v_dados.REDE                   := reg.REDE;
          v_dados.TIPO_DESPESA           := reg.TIPO_DESPESA;
          v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
          v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
          v_dados.CCODIPLAN              := reg.CCODIPLAN;
          v_dados.CDESCPLAN              := reg.CDESCPLAN;
          v_dados.NNUMETITU              := reg.NNUMETITU;
          v_dados.TIPO_PESSOA            := reg.TIPO_PESSOA;
          v_dados.CBENETITU              := reg.CBENETITU;
          v_dados.NATUREZA_BENEFICIARIO  := reg.NATUREZA_BENEFICIARIO;
          v_dados.CNATUTITU              := reg.CNATUTITU;
          v_dados.CMODAPLAN              := reg.CMODAPLAN;
          v_dados.VALOR                  := reg.VALOR;
          v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
          v_dados.DATA_FINAL             := reg.DATA_FINAL;
          v_dados.DATA_CREDITO           := reg.DATA_CREDITO;
          v_dados.ID_USUARIO             := reg.ID_USUARIO;
          v_dados.ID_TITULAR             := reg.ID_TITULAR;
          v_dados.NUTITUSUA              := reg.NUTITUSUA;
          v_dados.ID_ORIGINAL            := reg.ID_ORIGINAL;
          v_dados.DESCRICAO              := reg.DESCRICAO;
          v_dados.TIPO_DADO              := reg.TIPO_DADO;
          v_dados.COMPETENCIA_BASE_RN314 := reg.COMPETENCIA_BASE_RN314;
          v_dados.ID_GUIA                := reg.ID_GUIA;
          v_dados.ID_CONTA               := reg.ID_CONTA;
          v_dados.NNPARPACON             := reg.NNPARPACON;
          v_dados.DATA_CONTA             := reg.DATA_CONTA;
          v_dados.ID_PRESTADOR           := reg.ID_PRESTADOR;
          v_dados.NNUMEADPR              := reg.NNUMEADPR;
          v_dados.CTRECTXMEN             := reg.CTRECTXMEN;
          v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
          v_dados.BASE_ISS_FATURAMENTO   := reg.BASE_ISS_FATURAMENTO;
          v_dados.CCTB_CONGE             := reg.CCTB_CONGE;
          v_dados.CCTB_LOPG              := reg.CCTB_LOPG;
          v_dados.NNUMECONT              := reg.NNUMECONT;
          v_dados.CFLAGPAGA              := reg.CFLAGPAGA;
          v_dados.CPAGOPAGA              := reg.CPAGOPAGA;
          v_dados.CCOMPPAGA              := reg.CCOMPPAGA;
          v_dados.CSITUTITU              := reg.CSITUTITU;
          v_dados.CANS_PLAN              := reg.CANS_PLAN;
          v_dados.CCINTPAGA              := reg.CCINTPAGA;
          v_dados.CTIPODUSPG             := reg.CTIPODUSPG;
          v_dados.DCANCPAGA              := reg.DCANCPAGA;
          v_dados.DINATPAGA              := reg.DINATPAGA;
          v_dados.DPARCPAGA              := reg.DPARCPAGA;
          v_dados.DGERAPAGA              := reg.DGERAPAGA;
          v_dados.DPAGAPAGA              := reg.DPAGAPAGA;
          v_dados.DVENCPAGA              := reg.DVENCPAGA;
          v_dados.DCONTTITU              := reg.DCONTTITU;
          v_dados.DCREDPAGA              := reg.DCREDPAGA;
          v_dados.DSITUTITU              := reg.DSITUTITU;
          v_dados.COMPETENCIA_BASE       := reg.COMPETENCIA_BASE;
          v_dados.DINICPAGA              := reg.DINICPAGA;
          v_dados.DFINAPAGA              := reg.DFINAPAGA;
          v_dados.DVIGETITU              := reg.DVIGETITU;
          v_dados.NNUMESETOR             := reg.NNUMESETOR;
          v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
          v_dados.NNUMELOPG              := reg.NNUMELOPG;
          v_dados.NNUMECONGE             := reg.NNUMECONGE;
          v_dados.NNUMEESTAB             := reg.NNUMEESTAB;
          v_dados.NENVILOPG              := reg.NENVILOPG;
          v_dados.NNUMEUSUA              := reg.NNUMEUSUA;
          v_dados.NNUMEEMPR              := reg.NNUMEEMPR;
          v_dados.NVENCPAGA              := reg.NVENCPAGA;
          v_dados.NVMENPAGA              := reg.NVMENPAGA;
          v_dados.CANS_TITU              := reg.CANS_TITU;
          pipe row (v_dados);
        end if;
      end loop;

      --Não devo listar demais sequencias para o Quadro de PPCNG
      if ( (p_Quadro is null) or ( (p_Quadro <> '1') and (p_Quadro <> '7') ) ) then

        --Subsidio
        for reg in (select hsspaga.nnumepaga,  hsspaga.dcredpaga data_credito,       hsspaga.nvencpaga, hsspaga.nvmenpaga,
                           hsspaga.cflagpaga,  hsspaga.cpagopaga, hsspaga.ccomppaga, hsspaga.dcancpaga, hsspaga.dinatpaga, hsspaga.dparcpaga,
                           hsspaga.dpagapaga,  hsspaga.dvencpaga, hsspaga.ndocupaga, hsspaga.dgerapaga, hsspaga.ccintpaga, hsspaga.nutitusua,
                           hsspaga.dcredpaga,  hsspaga.dinicpaga, hsspaga.dfinapaga, hsspaga.nnumeusua, hsspaga.nnumesetor, hsspaga.nenvilopg,
                           hssusupg.nnumeusua id_usuario,
                           hssusua.ntituusua id_titular,
                           hssplan.nnumeplan, hssplan.clei_plan, hssplan.ccobeplan, hssplan.ccodiplan,
                           hssplan.cdescplan, hssplan.cmodaplan, hssplan.cans_plan,
                           nvl(-nsubsusupg,0)  valor, 'S' ctipoduspg,
                           decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),'7',trunc(hsspaga.dgerapaga),'8',hsspaga.dinicpaga,'9',hsspaga.dinicpaga,hsspaga.dinicpaga) data_inicial,
                           decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),'7',trunc(hsspaga.dgerapaga),'8',hsspaga.dinicpaga,'9',hsspaga.dinicpaga,'10',hsspaga.dinicpaga,hsspaga.dfinapaga) data_final,
                           hssusupg.norippaga id_original,
                           hsstitu.csitutitu,  hsstitu.dconttitu,  hsstitu.nnumetitu, hsstitu.dsitutitu,
                           hsstitu.nnumeconge, hsspaga.nnumeestab, hsstitu.nnumeempr, hsstitu.dvigetitu, hsstitu.cans_titu,
                           decode(nvl(hsstitu.cbenetitu,'1'),'1','B','2','B','3','C','5','5','6','F') cbenetitu, hsstitu.cbenetitu natureza_beneficiario, hsstitu.cnatutitu,
                           case when v_cconceitoplanocont = 'C' then
                                  decode(hsstitu.nnumeempr,null,'PF',decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                                when v_cconceitoplanocont = 'P' then
                                  decode(hsstitu.nnumeempr,null,decode(cnatutitu,'3','PJ','4','PJ','PF'),decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                           end tipo_pessoa,
                           nvl(hssconge.cctb_conge,'S') cctb_conge,
                           hsslopg.nnumelopg, hsslopg.cctb_lopg,hsslopg.nnumecont,
                           decode(p_cceconf,'8',nvl(hsspaga.dinicpaga,hsspaga.dgerapaga),'9',hsspaga.dgerapaga,'10',hsspaga.dgerapaga) competencia_base,
                           decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),'7',trunc(hsspaga.dgerapaga),hsspaga.dinicpaga) competencia_base_rn314,
                           2 sequencia,-3 id, 'S' contabiliza, ' ' despesa, ' ' rede, ' ' tipo_despesa,
                           'Subsídio' descricao,'USUPG' tipo_dado,
                           to_number(NULL) id_guia, to_number(NULL) id_conta, to_number(NULL) nnparpacon, to_date(null) data_conta, to_number(null) id_prestador,
                           to_number(null) nnumeadpr, 'A' ctrectxmen, 'S' base_iss_faturamento
                      from hsspaga, hssusupg, hssusua, hssplan, hsstitu, hssconge, hsslopg
                     where hsspaga.nnumepaga   = mensalidades.nnumepaga
                       and hsspaga.nnumepaga   = hssusupg.nnumepaga
                       and hssusupg.nnumeusua  = hssusua.nnumeusua
                       and hssusupg.nnumeplan  = hssplan.nnumeplan
                       and hsspaga.nnumelopg   = hsslopg.nnumelopg
                       and hsslopg.cctb_lopg   = 'S'
                       and hssusua.nnumetitu   = hsstitu.nnumetitu
                       and hsstitu.nnumeconge  = hssconge.nnumeconge(+)
                       and hssusupg.nsubsusupg > 0) loop

          if reg.cctb_conge = 'S' then
            v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
            v_dados.SEQUENCIA              := reg.SEQUENCIA;
            v_dados.ID                     := reg.ID;
            v_dados.CONTABILIZA            := reg.CONTABILIZA;
            v_dados.DESPESA                := reg.DESPESA;
            v_dados.REDE                   := reg.REDE;
            v_dados.TIPO_DESPESA           := reg.TIPO_DESPESA;
            v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
            v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
            v_dados.CCODIPLAN              := reg.CCODIPLAN;
            v_dados.CDESCPLAN              := reg.CDESCPLAN;
            v_dados.NNUMETITU              := reg.NNUMETITU;
            v_dados.TIPO_PESSOA            := reg.TIPO_PESSOA;
            v_dados.CBENETITU              := reg.CBENETITU;
            v_dados.NATUREZA_BENEFICIARIO  := reg.NATUREZA_BENEFICIARIO;
            v_dados.CNATUTITU              := reg.CNATUTITU;
            v_dados.CMODAPLAN              := reg.CMODAPLAN;
            v_dados.VALOR                  := reg.VALOR;
            v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
            v_dados.DATA_FINAL             := reg.DATA_FINAL;
            v_dados.DATA_CREDITO           := reg.DATA_CREDITO;
            v_dados.ID_USUARIO             := reg.ID_USUARIO;
            v_dados.ID_TITULAR             := reg.ID_TITULAR;
            v_dados.NUTITUSUA              := reg.NUTITUSUA;
            v_dados.ID_ORIGINAL            := reg.ID_ORIGINAL;
            v_dados.DESCRICAO              := reg.DESCRICAO;
            v_dados.TIPO_DADO              := reg.TIPO_DADO;
            v_dados.COMPETENCIA_BASE_RN314 := reg.COMPETENCIA_BASE_RN314;
            v_dados.ID_GUIA                := reg.ID_GUIA;
            v_dados.ID_CONTA               := reg.ID_CONTA;
            v_dados.NNPARPACON             := reg.NNPARPACON;
            v_dados.DATA_CONTA             := reg.DATA_CONTA;
            v_dados.ID_PRESTADOR           := reg.ID_PRESTADOR;
            v_dados.NNUMEADPR              := reg.NNUMEADPR;
            v_dados.CTRECTXMEN             := reg.CTRECTXMEN;
            v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
            v_dados.BASE_ISS_FATURAMENTO   := reg.BASE_ISS_FATURAMENTO;
            v_dados.CCTB_CONGE             := reg.CCTB_CONGE;
            v_dados.CCTB_LOPG              := reg.CCTB_LOPG;
            v_dados.NNUMECONT              := reg.NNUMECONT;
            v_dados.CFLAGPAGA              := reg.CFLAGPAGA;
            v_dados.CPAGOPAGA              := reg.CPAGOPAGA;
            v_dados.CCOMPPAGA              := reg.CCOMPPAGA;
            v_dados.CSITUTITU              := reg.CSITUTITU;
            v_dados.CANS_PLAN              := reg.CANS_PLAN;
            v_dados.CCINTPAGA              := reg.CCINTPAGA;
            v_dados.CTIPODUSPG             := reg.CTIPODUSPG;
            v_dados.DCANCPAGA              := reg.DCANCPAGA;
            v_dados.DINATPAGA              := reg.DINATPAGA;
            v_dados.DPARCPAGA              := reg.DPARCPAGA;
            v_dados.DGERAPAGA              := reg.DGERAPAGA;
            v_dados.DPAGAPAGA              := reg.DPAGAPAGA;
            v_dados.DVENCPAGA              := reg.DVENCPAGA;
            v_dados.DCONTTITU              := reg.DCONTTITU;
            v_dados.DCREDPAGA              := reg.DCREDPAGA;
            v_dados.DSITUTITU              := reg.DSITUTITU;
            v_dados.COMPETENCIA_BASE       := reg.COMPETENCIA_BASE;
            v_dados.DINICPAGA              := reg.DINICPAGA;
            v_dados.DFINAPAGA              := reg.DFINAPAGA;
            v_dados.DVIGETITU              := reg.DVIGETITU;
            v_dados.NNUMESETOR             := reg.NNUMESETOR;
            v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
            v_dados.NNUMELOPG              := reg.NNUMELOPG;
            v_dados.NNUMECONGE             := reg.NNUMECONGE;
            v_dados.NNUMEESTAB             := reg.NNUMEESTAB;
            v_dados.NENVILOPG              := reg.NENVILOPG;
            v_dados.NNUMEUSUA              := reg.NNUMEUSUA;
            v_dados.NNUMEEMPR              := reg.NNUMEEMPR;
            v_dados.NVENCPAGA              := reg.NVENCPAGA;
            v_dados.NVMENPAGA              := reg.NVMENPAGA;
            v_dados.CANS_TITU              := reg.CANS_TITU;
          pipe row (v_dados);
        end if;
      end loop;

        --Subsidio
        for reg in (select hsspaga.nnumepaga,  hsspaga.dcredpaga data_credito,       hsspaga.nvencpaga, hsspaga.nvmenpaga,
                           hsspaga.cflagpaga,  hsspaga.cpagopaga, hsspaga.ccomppaga, hsspaga.dcancpaga, hsspaga.dinatpaga, hsspaga.dparcpaga,
                           hsspaga.dpagapaga,  hsspaga.dvencpaga, hsspaga.ndocupaga, hsspaga.dgerapaga, hsspaga.ccintpaga, hsspaga.nutitusua,
                           hsspaga.dcredpaga,  hsspaga.dinicpaga, hsspaga.dfinapaga, hsspaga.nnumeusua, hsspaga.nnumesetor, hsspaga.nenvilopg,
                           hssusupg.nnumeusua id_usuario,
                           hssusua.ntituusua id_titular,
                           hssplan.nnumeplan, hssplan.clei_plan, hssplan.ccobeplan, hssplan.ccodiplan,
                           hssplan.cdescplan, hssplan.cmodaplan, hssplan.cans_plan,
                           nvl(-nsubsusupg,0)  valor, 'S' ctipoduspg,
                           decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),'7',trunc(hsspaga.dgerapaga),'8',hsspaga.dinicpaga,'9',hsspaga.dinicpaga,hsspaga.dinicpaga) data_inicial,
                           decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),'7',trunc(hsspaga.dgerapaga),'8',hsspaga.dinicpaga,'9',hsspaga.dinicpaga,'10',hsspaga.dinicpaga,hsspaga.dfinapaga) data_final,
                           hssusupg.norippaga id_original,
                           hsstitu.csitutitu,  hsstitu.dconttitu,  hsstitu.nnumetitu, hsstitu.dsitutitu,
                           hsstitu.nnumeconge, hsspaga.nnumeestab, hsstitu.nnumeempr, hsstitu.dvigetitu, hsstitu.cans_titu,
                           decode(nvl(hsstitu.cbenetitu,'1'),'1','B','2','B','3','C','5','5','6','F') cbenetitu, hsstitu.cbenetitu natureza_beneficiario, hsstitu.cnatutitu,
                           case when v_cconceitoplanocont = 'C' then
                                  decode(hsstitu.nnumeempr,null,'PF',decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                                when v_cconceitoplanocont = 'P' then
                                  decode(hsstitu.nnumeempr,null,decode(cnatutitu,'3','PJ','4','PJ','PF'),decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                           end tipo_pessoa,
                           nvl(hssconge.cctb_conge,'S') cctb_conge,
                           hsslopg.nnumelopg, hsslopg.cctb_lopg,hsslopg.nnumecont,
                           decode(p_cceconf,'8',nvl(hsspaga.dinicpaga,hsspaga.dgerapaga),'9',hsspaga.dgerapaga,'10',hsspaga.dgerapaga) competencia_base,
                           decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),'7',trunc(hsspaga.dgerapaga),hsspaga.dinicpaga) competencia_base_rn314,
                           2 sequencia,-3 id, 'S' contabiliza, ' ' despesa, ' ' rede, ' ' tipo_despesa,
                           'Subsídio' descricao,'USUPG' tipo_dado,
                           to_number(NULL) id_guia, to_number(NULL) id_conta, to_number(NULL) nnparpacon, to_date(null) data_conta, to_number(null) id_prestador,
                           to_number(null) nnumeadpr, 'A' ctrectxmen, 'S' base_iss_faturamento
                      from hsspaga, hssusupg, hssusua, hssplan, hsstitu, hssconge, hsslopg
                     where hsspaga.nnumepaga   = mensalidades.nnumepaga
                       and hsspaga.nnumepaga   = hssusupg.nnumepaga
                       and hssusupg.nnumeusua  = hssusua.nnumeusua
                       and hssusupg.nnumeplan  = hssplan.nnumeplan
                     and hsspaga.nnumelopg = hsslopg.nnumelopg
                     and hsslopg.cctb_lopg   = 'S'
                       and hssusua.nnumetitu   = hsstitu.nnumetitu
                     and hsstitu.nnumeconge = hssconge.nnumeconge(+)
                       and hssusupg.nsubsusupg < 0) loop

        if reg.cctb_conge = 'S' then
          v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
          v_dados.SEQUENCIA              := reg.SEQUENCIA;
          v_dados.ID                     := reg.ID;
          v_dados.CONTABILIZA            := reg.CONTABILIZA;
          v_dados.DESPESA                := reg.DESPESA;
          v_dados.REDE                   := reg.REDE;
          v_dados.TIPO_DESPESA           := reg.TIPO_DESPESA;
          v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
          v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
          v_dados.CCODIPLAN              := reg.CCODIPLAN;
          v_dados.CDESCPLAN              := reg.CDESCPLAN;
          v_dados.NNUMETITU              := reg.NNUMETITU;
          v_dados.TIPO_PESSOA            := reg.TIPO_PESSOA;
          v_dados.CBENETITU              := reg.CBENETITU;
            v_dados.NATUREZA_BENEFICIARIO  := reg.NATUREZA_BENEFICIARIO;
          v_dados.CNATUTITU              := reg.CNATUTITU;
          v_dados.CMODAPLAN              := reg.CMODAPLAN;
          v_dados.VALOR                  := reg.VALOR;
          v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
          v_dados.DATA_FINAL             := reg.DATA_FINAL;
          v_dados.DATA_CREDITO           := reg.DATA_CREDITO;
          v_dados.ID_USUARIO             := reg.ID_USUARIO;
          v_dados.ID_TITULAR             := reg.ID_TITULAR;
          v_dados.NUTITUSUA              := reg.NUTITUSUA;
          v_dados.ID_ORIGINAL            := reg.ID_ORIGINAL;
          v_dados.DESCRICAO              := reg.DESCRICAO;
          v_dados.TIPO_DADO              := reg.TIPO_DADO;
          v_dados.COMPETENCIA_BASE_RN314 := reg.COMPETENCIA_BASE_RN314;
          v_dados.ID_GUIA                := reg.ID_GUIA;
          v_dados.ID_CONTA               := reg.ID_CONTA;
          v_dados.NNPARPACON             := reg.NNPARPACON;
          v_dados.DATA_CONTA             := reg.DATA_CONTA;
          v_dados.ID_PRESTADOR           := reg.ID_PRESTADOR;
          v_dados.NNUMEADPR              := reg.NNUMEADPR;
          v_dados.CTRECTXMEN             := reg.CTRECTXMEN;
          v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
          v_dados.BASE_ISS_FATURAMENTO   := reg.BASE_ISS_FATURAMENTO;
          v_dados.CCTB_CONGE             := reg.CCTB_CONGE;
          v_dados.CCTB_LOPG              := reg.CCTB_LOPG;
          v_dados.NNUMECONT              := reg.NNUMECONT;
          v_dados.CFLAGPAGA              := reg.CFLAGPAGA;
          v_dados.CPAGOPAGA              := reg.CPAGOPAGA;
          v_dados.CCOMPPAGA              := reg.CCOMPPAGA;
            v_dados.CSITUTITU              := reg.CSITUTITU;
          v_dados.CANS_PLAN              := reg.CANS_PLAN;
          v_dados.CCINTPAGA              := reg.CCINTPAGA;
          v_dados.CTIPODUSPG             := reg.CTIPODUSPG;
          v_dados.DCANCPAGA              := reg.DCANCPAGA;
          v_dados.DINATPAGA              := reg.DINATPAGA;
          v_dados.DPARCPAGA              := reg.DPARCPAGA;
          v_dados.DGERAPAGA              := reg.DGERAPAGA;
          v_dados.DPAGAPAGA              := reg.DPAGAPAGA;
          v_dados.DVENCPAGA              := reg.DVENCPAGA;
          v_dados.DCONTTITU              := reg.DCONTTITU;
          v_dados.DCREDPAGA              := reg.DCREDPAGA;
            v_dados.DSITUTITU              := reg.DSITUTITU;
            v_dados.COMPETENCIA_BASE       := reg.COMPETENCIA_BASE;
          v_dados.DINICPAGA              := reg.DINICPAGA;
          v_dados.DFINAPAGA              := reg.DFINAPAGA;
          v_dados.DVIGETITU              := reg.DVIGETITU;
          v_dados.NNUMESETOR             := reg.NNUMESETOR;
          v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
          v_dados.NNUMELOPG              := reg.NNUMELOPG;
          v_dados.NNUMECONGE             := reg.NNUMECONGE;
            v_dados.NNUMEESTAB             := reg.NNUMEESTAB;
          v_dados.NENVILOPG              := reg.NENVILOPG;
          v_dados.NNUMEUSUA              := reg.NNUMEUSUA;
          v_dados.NNUMEEMPR              := reg.NNUMEEMPR;
          v_dados.NVENCPAGA              := reg.NVENCPAGA;
          v_dados.NVMENPAGA              := reg.NVMENPAGA;
          v_dados.CANS_TITU              := reg.CANS_TITU;
            pipe row (v_dados);
          end if;
        end loop;

        --Adesão
        for reg in (select hsspaga.nnumepaga,  hsspaga.dcredpaga data_credito,       hsspaga.nvencpaga, hsspaga.nvmenpaga,
                           hsspaga.cflagpaga,  hsspaga.cpagopaga, hsspaga.ccomppaga, hsspaga.dcancpaga, hsspaga.dinatpaga, hsspaga.dparcpaga,
                           hsspaga.dpagapaga,  hsspaga.dvencpaga, hsspaga.ndocupaga, hsspaga.dgerapaga, hsspaga.ccintpaga, hsspaga.nutitusua,
                           hsspaga.dcredpaga,  hsspaga.dinicpaga, hsspaga.dfinapaga, hsspaga.nnumeusua, hsspaga.nnumesetor, hsspaga.nenvilopg,
                           hssusupg.nnumeusua id_usuario,
                           hssusua.ntituusua id_titular,
                           hssplan.nnumeplan, hssplan.clei_plan, hssplan.ccobeplan, hssplan.ccodiplan,
                           hssplan.cdescplan, hssplan.cmodaplan, hssplan.cans_plan,
                           nvl(nvaloduspg,0) valor, ctipoduspg,
                           decode(p_cceconf,'6',trunc(dgerapaga),'7',trunc(dgerapaga),'8',dinicpaga,'9',dinicpaga,dinicpaga) data_inicial,
                           decode(p_cceconf,'6',trunc(dgerapaga),'7',trunc(dgerapaga),'8',dinicpaga,'9',dinicpaga,'10',dinicpaga,dfinapaga) data_final,
                           nvl(hssduspg.norippaga,hssusupg.norippaga) id_original,
                           hsstitu.csitutitu,  hsstitu.dconttitu,  hsstitu.nnumetitu, hsstitu.dsitutitu,
                           hsstitu.nnumeconge, hsspaga.nnumeestab, hsstitu.nnumeempr, hsstitu.dvigetitu, hsstitu.cans_titu,
                           decode(nvl(hsstitu.cbenetitu,'1'),'1','B','2','B','3','C','5','5','6','F') cbenetitu, hsstitu.cbenetitu natureza_beneficiario, hsstitu.cnatutitu,
                           case when v_cconceitoplanocont = 'C' then
                                  decode(hsstitu.nnumeempr,null,'PF',decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                                when v_cconceitoplanocont = 'P' then
                                  decode(hsstitu.nnumeempr,null,decode(cnatutitu,'3','PJ','4','PJ','PF'),decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                           end tipo_pessoa,
                           nvl(hssconge.cctb_conge,'S') cctb_conge,
                           hsslopg.nnumelopg, hsslopg.cctb_lopg,hsslopg.nnumecont,
                           decode(p_cceconf,'8',nvl(dinicpaga,dgerapaga),'9',dgerapaga,'10',dgerapaga) competencia_base,
                           decode(p_cceconf,'6',trunc(dgerapaga),'7',trunc(dgerapaga),dinicpaga) competencia_base_rn314,
                           2 sequencia,-4 id, 'S' contabiliza, ' ' despesa, ' ' rede, ' ' tipo_despesa,
                           'Adesão' descricao,'USUPG' tipo_dado,
                           to_number(NULL) id_guia, to_number(NULL) id_conta, to_number(NULL) nnparpacon, to_date(null) data_conta, to_number(null) id_prestador,
                           to_number(null) nnumeadpr, 'A' ctrectxmen, 'S' base_iss_faturamento
                      from hsspaga, hssusupg, hssusua, hssplan, hssduspg, hsstitu, hssconge, hsslopg
                     where hsspaga.nnumepaga   = mensalidades.nnumepaga
                       and hsspaga.nnumepaga   = hssusupg.nnumepaga
                       and hssusupg.nnumeusua  = hssusua.nnumeusua
                       and hssusupg.nnumeplan  = hssplan.nnumeplan
                       and hssusupg.nnumepaga  = hssduspg.nnumepaga
                       and hssusupg.nnumeusua  = hssduspg.nnumeusua
                       and hssduspg.ctipoduspg = 'A'
                       and hsspaga.nnumelopg   = hsslopg.nnumelopg
                       and hsslopg.cctb_lopg   = 'S'
                       and hssusua.nnumetitu   = hsstitu.nnumetitu
                       and hsstitu.nnumeconge  = hssconge.nnumeconge(+)) loop

          if reg.cctb_conge = 'S' then
            v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
            v_dados.SEQUENCIA              := reg.SEQUENCIA;
            v_dados.ID                     := reg.ID;
            v_dados.CONTABILIZA            := reg.CONTABILIZA;
            v_dados.DESPESA                := reg.DESPESA;
            v_dados.REDE                   := reg.REDE;
            v_dados.TIPO_DESPESA           := reg.TIPO_DESPESA;
            v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
            v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
            v_dados.CCODIPLAN              := reg.CCODIPLAN;
            v_dados.CDESCPLAN              := reg.CDESCPLAN;
            v_dados.NNUMETITU              := reg.NNUMETITU;
            v_dados.TIPO_PESSOA            := reg.TIPO_PESSOA;
            v_dados.CBENETITU              := reg.CBENETITU;
            v_dados.NATUREZA_BENEFICIARIO  := reg.NATUREZA_BENEFICIARIO;
            v_dados.CNATUTITU              := reg.CNATUTITU;
            v_dados.CMODAPLAN              := reg.CMODAPLAN;
            v_dados.VALOR                  := reg.VALOR;
            v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
            v_dados.DATA_FINAL             := reg.DATA_FINAL;
            v_dados.DATA_CREDITO           := reg.DATA_CREDITO;
            v_dados.ID_USUARIO             := reg.ID_USUARIO;
            v_dados.ID_TITULAR             := reg.ID_TITULAR;
            v_dados.NUTITUSUA              := reg.NUTITUSUA;
            v_dados.ID_ORIGINAL            := reg.ID_ORIGINAL;
            v_dados.DESCRICAO              := reg.DESCRICAO;
            v_dados.TIPO_DADO              := reg.TIPO_DADO;
            v_dados.COMPETENCIA_BASE_RN314 := reg.COMPETENCIA_BASE_RN314;
            v_dados.ID_GUIA                := reg.ID_GUIA;
            v_dados.ID_CONTA               := reg.ID_CONTA;
            v_dados.NNPARPACON             := reg.NNPARPACON;
            v_dados.DATA_CONTA             := reg.DATA_CONTA;
            v_dados.ID_PRESTADOR           := reg.ID_PRESTADOR;
            v_dados.NNUMEADPR              := reg.NNUMEADPR;
            v_dados.CTRECTXMEN             := reg.CTRECTXMEN;
            v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
            v_dados.BASE_ISS_FATURAMENTO   := reg.BASE_ISS_FATURAMENTO;
            v_dados.CCTB_CONGE             := reg.CCTB_CONGE;
            v_dados.CCTB_LOPG              := reg.CCTB_LOPG;
            v_dados.NNUMECONT              := reg.NNUMECONT;
            v_dados.CFLAGPAGA              := reg.CFLAGPAGA;
            v_dados.CPAGOPAGA              := reg.CPAGOPAGA;
            v_dados.CCOMPPAGA              := reg.CCOMPPAGA;
            v_dados.CSITUTITU              := reg.CSITUTITU;
            v_dados.CANS_PLAN              := reg.CANS_PLAN;
            v_dados.CCINTPAGA              := reg.CCINTPAGA;
            v_dados.CTIPODUSPG             := reg.CTIPODUSPG;
            v_dados.DCANCPAGA              := reg.DCANCPAGA;
            v_dados.DINATPAGA              := reg.DINATPAGA;
            v_dados.DPARCPAGA              := reg.DPARCPAGA;
            v_dados.DGERAPAGA              := reg.DGERAPAGA;
            v_dados.DPAGAPAGA              := reg.DPAGAPAGA;
            v_dados.DVENCPAGA              := reg.DVENCPAGA;
            v_dados.DCONTTITU              := reg.DCONTTITU;
            v_dados.DCREDPAGA              := reg.DCREDPAGA;
            v_dados.DSITUTITU              := reg.DSITUTITU;
            v_dados.COMPETENCIA_BASE       := reg.COMPETENCIA_BASE;
            v_dados.DINICPAGA              := reg.DINICPAGA;
            v_dados.DFINAPAGA              := reg.DFINAPAGA;
            v_dados.DVIGETITU              := reg.DVIGETITU;
            v_dados.NNUMESETOR             := reg.NNUMESETOR;
            v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
            v_dados.NNUMELOPG              := reg.NNUMELOPG;
            v_dados.NNUMECONGE             := reg.NNUMECONGE;
            v_dados.NNUMEESTAB             := reg.NNUMEESTAB;
            v_dados.NENVILOPG              := reg.NENVILOPG;
            v_dados.NNUMEUSUA              := reg.NNUMEUSUA;
            v_dados.NNUMEEMPR              := reg.NNUMEEMPR;
            v_dados.NVENCPAGA              := reg.NVENCPAGA;
            v_dados.NVMENPAGA              := reg.NVMENPAGA;
            v_dados.CANS_TITU              := reg.CANS_TITU;
            pipe row (v_dados);
          end if;
        end loop;

        --Faturamento Mínimo
        for reg in (select hsspaga.nnumepaga,  hsspaga.dcredpaga data_credito,       hsspaga.nvencpaga, hsspaga.nvmenpaga,
                           hsspaga.cflagpaga,  hsspaga.cpagopaga, hsspaga.ccomppaga, hsspaga.dcancpaga, hsspaga.dinatpaga, hsspaga.dparcpaga,
                           hsspaga.dpagapaga,  hsspaga.dvencpaga, hsspaga.ndocupaga, hsspaga.dgerapaga, hsspaga.ccintpaga, hsspaga.nutitusua,
                           hsspaga.dcredpaga,  hsspaga.dinicpaga, hsspaga.dfinapaga, hsspaga.nnumeusua, hsspaga.nnumesetor, hsspaga.nenvilopg,
                           hsspaga.nnumeusua id_usuario,
                           hsspaga.nnumeusua id_titular,
                           hssplan.nnumeplan, hssplan.clei_plan, hssplan.ccobeplan, hssplan.ccodiplan,
                           hssplan.cdescplan, hssplan.cmodaplan, hssplan.cans_plan,
                           nvl(hssminfa.nvalominfa,0) valor,to_char(null) ctipoduspg,
                           hssminfa.dinicminfa data_inicial,
                           decode(p_cceconf,'8',hssminfa.dinicminfa,'9',hssminfa.dinicminfa,'10',hssminfa.dinicminfa,hssminfa.dfinaminfa) data_final,
                           hssminfa.norippaga id_original,
                           hsstitu.csitutitu,  hsstitu.dconttitu,  hsstitu.nnumetitu, hsstitu.dsitutitu,
                           hsstitu.nnumeconge, hsspaga.nnumeestab, hsstitu.nnumeempr, hsstitu.dvigetitu, hsstitu.cans_titu,
                           decode(nvl(hsstitu.cbenetitu,'1'),'1','B','2','B','3','C','5','5','6','F') cbenetitu, hsstitu.cbenetitu natureza_beneficiario, hsstitu.cnatutitu,
                           case when v_cconceitoplanocont = 'C' then
                                  decode(hsstitu.nnumeempr,null,'PF',decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                                when v_cconceitoplanocont = 'P' then
                                  decode(hsstitu.nnumeempr,null,decode(cnatutitu,'3','PJ','4','PJ','PF'),decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                           end tipo_pessoa,
                           nvl(hssconge.cctb_conge,'S') cctb_conge,
                           hsslopg.nnumelopg, hsslopg.cctb_lopg,hsslopg.nnumecont,
                           decode(p_cceconf,'8',nvl(hsspaga.dinicpaga,hsspaga.dgerapaga),'9',hsspaga.dgerapaga,'10',hsspaga.dgerapaga) competencia_base,
                           decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),'7',trunc(hsspaga.dgerapaga),hsspaga.dinicpaga) competencia_base_rn314,
                           3 sequencia,0 id, 'S' contabiliza, ' ' despesa, ' ' rede, ' ' tipo_despesa,
                           'Faturamento mínimo' descricao,'MINFA' tipo_dado,
                           to_number(NULL) id_guia, to_number(NULL) id_conta, to_number(NULL) nnparpacon, to_date(null) data_conta, to_number(null) id_prestador,
                           to_number(null) nnumeadpr, 'A' ctrectxmen, 'S' base_iss_faturamento
                      from hssminfa, hssplan, hsspaga, hsstitu, hssconge, hsslopg
                     where hsspaga.nnumepaga   = mensalidades.nnumepaga
                       and hssminfa.nnumeplan  = hssplan.nnumeplan
                       and hssminfa.nnumepaga  = hsspaga.nnumepaga
                       and hsspaga.nnumelopg   = hsslopg.nnumelopg
                       and hsslopg.cctb_lopg   = 'S'
                       and hsspaga.nnumetitu   = hsstitu.nnumetitu
                       and hsstitu.nnumeconge  = hssconge.nnumeconge(+)) loop

          if reg.cctb_conge = 'S' then
            v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
            v_dados.SEQUENCIA              := reg.SEQUENCIA;
            v_dados.ID                     := reg.ID;
            v_dados.CONTABILIZA            := reg.CONTABILIZA;
            v_dados.DESPESA                := reg.DESPESA;
            v_dados.REDE                   := reg.REDE;
            v_dados.TIPO_DESPESA           := reg.TIPO_DESPESA;
            v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
            v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
            v_dados.CCODIPLAN              := reg.CCODIPLAN;
            v_dados.CDESCPLAN              := reg.CDESCPLAN;
            v_dados.NNUMETITU              := reg.NNUMETITU;
            v_dados.TIPO_PESSOA            := reg.TIPO_PESSOA;
            v_dados.CBENETITU              := reg.CBENETITU;
            v_dados.NATUREZA_BENEFICIARIO  := reg.NATUREZA_BENEFICIARIO;
            v_dados.CNATUTITU              := reg.CNATUTITU;
            v_dados.CMODAPLAN              := reg.CMODAPLAN;
            v_dados.VALOR                  := reg.VALOR;
            v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
            v_dados.DATA_FINAL             := reg.DATA_FINAL;
            v_dados.DATA_CREDITO           := reg.DATA_CREDITO;
            v_dados.ID_USUARIO             := reg.ID_USUARIO;
            v_dados.ID_TITULAR             := reg.ID_TITULAR;
            v_dados.NUTITUSUA              := reg.NUTITUSUA;
            v_dados.ID_ORIGINAL            := reg.ID_ORIGINAL;
            v_dados.DESCRICAO              := reg.DESCRICAO;
            v_dados.TIPO_DADO              := reg.TIPO_DADO;
            v_dados.COMPETENCIA_BASE_RN314 := reg.COMPETENCIA_BASE_RN314;
            v_dados.ID_GUIA                := reg.ID_GUIA;
            v_dados.ID_CONTA               := reg.ID_CONTA;
            v_dados.NNPARPACON             := reg.NNPARPACON;
            v_dados.DATA_CONTA             := reg.DATA_CONTA;
            v_dados.ID_PRESTADOR           := reg.ID_PRESTADOR;
            v_dados.NNUMEADPR              := reg.NNUMEADPR;
            v_dados.CTRECTXMEN             := reg.CTRECTXMEN;
            v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
            v_dados.BASE_ISS_FATURAMENTO   := reg.BASE_ISS_FATURAMENTO;
            v_dados.CCTB_CONGE             := reg.CCTB_CONGE;
            v_dados.CCTB_LOPG              := reg.CCTB_LOPG;
            v_dados.NNUMECONT              := reg.NNUMECONT;
            v_dados.CFLAGPAGA              := reg.CFLAGPAGA;
            v_dados.CPAGOPAGA              := reg.CPAGOPAGA;
            v_dados.CCOMPPAGA              := reg.CCOMPPAGA;
            v_dados.CSITUTITU              := reg.CSITUTITU;
            v_dados.CANS_PLAN              := reg.CANS_PLAN;
            v_dados.CCINTPAGA              := reg.CCINTPAGA;
            v_dados.CTIPODUSPG             := reg.CTIPODUSPG;
            v_dados.DCANCPAGA              := reg.DCANCPAGA;
            v_dados.DINATPAGA              := reg.DINATPAGA;
            v_dados.DPARCPAGA              := reg.DPARCPAGA;
            v_dados.DGERAPAGA              := reg.DGERAPAGA;
            v_dados.DPAGAPAGA              := reg.DPAGAPAGA;
            v_dados.DVENCPAGA              := reg.DVENCPAGA;
            v_dados.DCONTTITU              := reg.DCONTTITU;
            v_dados.DCREDPAGA              := reg.DCREDPAGA;
            v_dados.DSITUTITU              := reg.DSITUTITU;
            v_dados.COMPETENCIA_BASE       := reg.COMPETENCIA_BASE;
            v_dados.DINICPAGA              := reg.DINICPAGA;
            v_dados.DFINAPAGA              := reg.DFINAPAGA;
            v_dados.DVIGETITU              := reg.DVIGETITU;
            v_dados.NNUMESETOR             := reg.NNUMESETOR;
            v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
            v_dados.NNUMELOPG              := reg.NNUMELOPG;
            v_dados.NNUMECONGE             := reg.NNUMECONGE;
            v_dados.NNUMEESTAB             := reg.NNUMEESTAB;
            v_dados.NENVILOPG              := reg.NENVILOPG;
            v_dados.NNUMEUSUA              := reg.NNUMEUSUA;
            v_dados.NNUMEEMPR              := reg.NNUMEEMPR;
            v_dados.NVENCPAGA              := reg.NVENCPAGA;
            v_dados.NVMENPAGA              := reg.NVMENPAGA;
            v_dados.CANS_TITU              := reg.CANS_TITU;
          pipe row (v_dados);
        end if;
      end loop;
      end if;
    end loop;

    for mensalidades in (select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro is null
                            and exists (select nnumepaga from hssduspg
                                                        where hssduspg.ctipoduspg = 'N'
                                                          and hssduspg.dinicduspg >= p_DataInicio
                                                          and hssduspg.dinicduspg < p_DataFim + 1
                                                          and hssduspg.nnumepaga = hsspaga.nnumepaga)
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '0'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select nnumepaga from hssduspg
                                                        where hssduspg.ctipoduspg = 'N'
                                                          and hssduspg.dinicduspg >= p_DataInicio
                                                          and hssduspg.dinicduspg < p_DataFim + 1
                                                          and hssduspg.nnumepaga = hsspaga.nnumepaga)
                            and ((hsspaga.cpagopaga = 'N') or (hsspaga.cpagopaga = 'S' and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) > p_DataFim))
                            and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                            and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                            and ((hsspaga.dparcpaga is null) or (hsspaga.dparcpaga > p_DataFim))
                            and ((hsspaga.cflagpaga <> 'P') or ((hsspaga.cflagpaga = 'P') and (hsspaga.dgerapaga < p_DataFim + 1)))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '1'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select nnumepaga from hssduspg
                                                        where hssduspg.ctipoduspg = 'N'
                                                          and hssduspg.dinicduspg >= p_DataInicio
                                                          and hssduspg.dinicduspg < p_DataFim + 1
                                                          and hssduspg.dfinaduspg > p_DataFim
                                                          and hssduspg.nnumepaga = hsspaga.nnumepaga)
                            and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                            and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                            and hsspaga.cflagpaga <> 'P'
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '2'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select nnumepaga from hssduspg
                                                        where hssduspg.ctipoduspg = 'N'
                                                          and hssduspg.dinicduspg > p_DataFim
                                                          and hssduspg.nnumepaga = hsspaga.nnumepaga)
                     and ((hsspaga.cpagopaga = 'S') and (decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim + 1))
                     and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                     and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                     and ((hsspaga.dparcpaga is null) or (hsspaga.dparcpaga > p_DataFim))
                            and ((hsspaga.cflagpaga <> 'P') or ((hsspaga.cflagpaga = 'P') and (hsspaga.dgerapaga < p_DataFim + 1)))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '3'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssduspg.nnumepaga
                                          from hssduspg
                                         where nnumepaga = hsspaga.nnumepaga
                                           and hssduspg.ctipoduspg = 'N'
                                           and ((hsspaga.cpagopaga = 'N' and dinicduspg < p_DataFim + 1 ) or
                                                (hsspaga.cpagopaga = 'S' and dinicduspg < p_DataFim + 1 and (decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) > p_DataFim or
                                                                                                            decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim + 1 and dinicduspg > p_DataFim))))
                            and decode(p_cceconf,'8',nvl(dinicpaga,dgerapaga),'9',dgerapaga,'10',dgerapaga) < p_DataFim + 1
                            and dgerapaga < p_DataFim + 1
                            and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                            and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                            and ((hsspaga.dparcpaga is null) or (hsspaga.dparcpaga > p_DataFim))
                            and ((hsspaga.cflagpaga <> 'P') or
                                 ((hsspaga.cflagpaga = 'P') and (hsspaga.dgerapaga < p_DataFim + 1) ))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '4'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) >= p_DataInicio
                            and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim + 1
                          union all
                          select hsspaga.nnumepaga
                            from hsspaga
                           where (p_Quadro = '6' or p_Quadro = '10')
                             and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                             and exists (select nnumepaga from hssduspg
                                           where hssduspg.ctipoduspg = 'N'
                                             and hssduspg.dinicduspg >= p_DataInicio
                                             and hssduspg.dinicduspg < p_DataFim + 1
                                             and hssduspg.nnumepaga = hsspaga.nnumepaga
                                             and nvl(hsspaga.dcancpaga,dinicduspg) >= dinicduspg
                                             and nvl(hsspaga.dinatpaga,dinicduspg) >= dinicduspg)
                             and hsspaga.cflagpaga <> 'P'
                             and corigpaga <> 'D'
                          union all
                          select hsspaga.nnumepaga
                            from hsspaga
                           where p_Quadro = '7'
                             and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                             and exists (select nnumepaga from hssduspg
                                           where hssduspg.ctipoduspg = 'N'
                                             and hssduspg.dinicduspg >= p_DataInicio
                                             and hssduspg.dinicduspg < p_DataFim + 1
                                             and hssduspg.nnumepaga = hsspaga.nnumepaga
                                             and nvl(hsspaga.dcancpaga,dinicduspg) >= dinicduspg
                                             and nvl(hsspaga.dinatpaga,dinicduspg) >= dinicduspg)
                             and hsspaga.cflagpaga <> 'P'
                             and corigpaga <> 'D'
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '8'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and hsspaga.dcancpaga >= p_DataInicio
                            and hsspaga.dcancpaga < p_DataFim + 1
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '9'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and hsspaga.dinatpaga >= p_DataInicio
                            and hsspaga.dinatpaga < p_DataFim + 1) loop

      --Anualidade
      for reg in (select  hsspaga.nnumepaga,  hsspaga.dcredpaga data_credito,       hsspaga.nvencpaga, hsspaga.nvmenpaga,
                          hsspaga.cflagpaga,  hsspaga.cpagopaga, hsspaga.ccomppaga, hsspaga.dcancpaga, hsspaga.dinatpaga, hsspaga.dparcpaga,
                          hsspaga.dpagapaga,  hsspaga.dvencpaga, hsspaga.ndocupaga, hsspaga.dgerapaga, hsspaga.ccintpaga, hsspaga.nutitusua,
                          hsspaga.dcredpaga,  hsspaga.dinicpaga, hsspaga.dfinapaga, hsspaga.nnumeusua, hsspaga.nnumesetor, hsspaga.nenvilopg,
                          hssusupg.nnumeusua id_usuario,
                          hssusua.ntituusua id_titular,
                          hssplan.nnumeplan, hssplan.clei_plan, hssplan.ccobeplan, hssplan.ccodiplan,
                          hssplan.cdescplan, hssplan.cmodaplan, hssplan.cans_plan,
                          nvl(hssduspg.nvaloduspg,0) valor, ctipoduspg,
                          hssduspg.dinicduspg data_inicial,
                          hssduspg.dfinaduspg data_final,
                          nvl(hssduspg.norippaga,hssusupg.norippaga) id_original,
                          hsstitu.csitutitu,  hsstitu.dconttitu,  hsstitu.nnumetitu, hsstitu.dsitutitu,
                          hsstitu.nnumeconge, hsspaga.nnumeestab, hsstitu.nnumeempr, hsstitu.dvigetitu, hsstitu.cans_titu,
                          decode(nvl(hsstitu.cbenetitu,'1'),'1','B','2','B','3','C','5','5','6','F') cbenetitu, hsstitu.cbenetitu natureza_beneficiario, hsstitu.cnatutitu,
                          case when v_cconceitoplanocont = 'C' then
                                 decode(hsstitu.nnumeempr,null,'PF',decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                               when v_cconceitoplanocont = 'P' then
                                 decode(hsstitu.nnumeempr,null,decode(cnatutitu,'3','PJ','4','PJ','PF'),decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                          end tipo_pessoa,
                          nvl(hssconge.cctb_conge,'S') cctb_conge,
                          hsslopg.nnumelopg, hsslopg.cctb_lopg,hsslopg.nnumecont,
                          decode(p_cceconf,'8',nvl(hsspaga.dinicpaga,hsspaga.dgerapaga),'9',hsspaga.dgerapaga,'10',hsspaga.dgerapaga) competencia_base,
                          decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),'7',trunc(hsspaga.dgerapaga),hssduspg.dinicduspg) competencia_base_rn314,
                          case when ((v_cposppcng = 'R') and hssplan.cmodaplan = '2') or (v_cposppcng = 'T') then 20 else 1 end sequencia,
                          0 id, 'S' contabiliza, ' ' despesa, ' ' rede, ' ' tipo_despesa,
                          'Mensalidade/Contribuição Saúde' descricao,'USUPG' tipo_dado,
                          to_number(NULL) id_guia, to_number(NULL) id_conta, to_number(NULL) nnparpacon, to_date(null) data_conta, to_number(null) id_prestador,
                          to_number(null) nnumeadpr, 'A' ctrectxmen, 'S' base_iss_faturamento
                     from hsspaga, hssusupg, hssusua, hssplan, hssduspg, hsstitu, hssconge, hsslopg
                    where hsspaga.nnumepaga   = mensalidades.nnumepaga
                      and hsspaga.nnumepaga   = hssusupg.nnumepaga
                      and hssusupg.nnumeusua  = hssusua.nnumeusua
                      and hssusupg.nnumeplan  = hssplan.nnumeplan
                      and hssusupg.nnumepaga  = hssduspg.nnumepaga
                      and hssusupg.nnumeusua  = hssduspg.nnumeusua
                      and hssduspg.ctipoduspg = 'N'
                     and hsspaga.nnumelopg = hsslopg.nnumelopg
                     and hsslopg.cctb_lopg   = 'S'
                      and hsspaga.nnumetitu   = hsstitu.nnumetitu
                      and hsstitu.nnumeconge  = hssconge.nnumeconge(+)) loop

        if reg.cctb_conge = 'S' then
          v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
          v_dados.SEQUENCIA              := reg.SEQUENCIA;
          v_dados.ID                     := reg.ID;
          v_dados.CONTABILIZA            := reg.CONTABILIZA;
          v_dados.DESPESA                := reg.DESPESA;
          v_dados.REDE                   := reg.REDE;
          v_dados.TIPO_DESPESA           := reg.TIPO_DESPESA;
          v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
          v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
          v_dados.CCODIPLAN              := reg.CCODIPLAN;
          v_dados.CDESCPLAN              := reg.CDESCPLAN;
          v_dados.NNUMETITU              := reg.NNUMETITU;
          v_dados.TIPO_PESSOA            := reg.TIPO_PESSOA;
          v_dados.CBENETITU              := reg.CBENETITU;
          v_dados.NATUREZA_BENEFICIARIO  := reg.NATUREZA_BENEFICIARIO;
          v_dados.CNATUTITU              := reg.CNATUTITU;
          v_dados.CMODAPLAN              := reg.CMODAPLAN;
          v_dados.VALOR                  := reg.VALOR;
          v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
          v_dados.DATA_FINAL             := reg.DATA_FINAL;
          v_dados.DATA_CREDITO           := reg.DATA_CREDITO;
          v_dados.ID_USUARIO             := reg.ID_USUARIO;
          v_dados.ID_TITULAR             := reg.ID_TITULAR;
          v_dados.NUTITUSUA              := reg.NUTITUSUA;
          v_dados.ID_ORIGINAL            := reg.ID_ORIGINAL;
          v_dados.DESCRICAO              := reg.DESCRICAO;
          v_dados.TIPO_DADO              := reg.TIPO_DADO;
          v_dados.COMPETENCIA_BASE_RN314 := reg.COMPETENCIA_BASE_RN314;
          v_dados.ID_GUIA                := reg.ID_GUIA;
          v_dados.ID_CONTA               := reg.ID_CONTA;
          v_dados.NNPARPACON             := reg.NNPARPACON;
          v_dados.DATA_CONTA             := reg.DATA_CONTA;
          v_dados.ID_PRESTADOR           := reg.ID_PRESTADOR;
          v_dados.NNUMEADPR              := reg.NNUMEADPR;
          v_dados.CTRECTXMEN             := reg.CTRECTXMEN;
          v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
          v_dados.BASE_ISS_FATURAMENTO   := reg.BASE_ISS_FATURAMENTO;
          v_dados.CCTB_CONGE             := reg.CCTB_CONGE;
          v_dados.CCTB_LOPG              := reg.CCTB_LOPG;
          v_dados.NNUMECONT              := reg.NNUMECONT;
          v_dados.CFLAGPAGA              := reg.CFLAGPAGA;
          v_dados.CPAGOPAGA              := reg.CPAGOPAGA;
          v_dados.CCOMPPAGA              := reg.CCOMPPAGA;
          v_dados.CSITUTITU              := reg.CSITUTITU;
          v_dados.CANS_PLAN              := reg.CANS_PLAN;
          v_dados.CCINTPAGA              := reg.CCINTPAGA;
          v_dados.CTIPODUSPG             := reg.CTIPODUSPG;
          v_dados.DCANCPAGA              := reg.DCANCPAGA;
          v_dados.DINATPAGA              := reg.DINATPAGA;
          v_dados.DPARCPAGA              := reg.DPARCPAGA;
          v_dados.DGERAPAGA              := reg.DGERAPAGA;
          v_dados.DPAGAPAGA              := reg.DPAGAPAGA;
          v_dados.DVENCPAGA              := reg.DVENCPAGA;
          v_dados.DCONTTITU              := reg.DCONTTITU;
          v_dados.DCREDPAGA              := reg.DCREDPAGA;
          v_dados.DSITUTITU              := reg.DSITUTITU;
          v_dados.COMPETENCIA_BASE       := reg.COMPETENCIA_BASE;
          v_dados.DINICPAGA              := reg.DINICPAGA;
          v_dados.DFINAPAGA              := reg.DFINAPAGA;
          v_dados.DVIGETITU              := reg.DVIGETITU;
          v_dados.NNUMESETOR             := reg.NNUMESETOR;
          v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
          v_dados.NNUMELOPG              := reg.NNUMELOPG;
          v_dados.NNUMECONGE             := reg.NNUMECONGE;
          v_dados.NNUMEESTAB             := reg.NNUMEESTAB;
          v_dados.NENVILOPG              := reg.NENVILOPG;
          v_dados.NNUMEUSUA              := reg.NNUMEUSUA;
          v_dados.NNUMEEMPR              := reg.NNUMEEMPR;
          v_dados.NVENCPAGA              := reg.NVENCPAGA;
          v_dados.NVMENPAGA              := reg.NVMENPAGA;
          v_dados.CANS_TITU              := reg.CANS_TITU;
          pipe row (v_dados);
        end if;
      end loop;
    end loop;
  end Fun_Comp_Mensalidade;

  function Fun_Comp_Copart(p_DataInicio in Date , p_DataFim in Date, p_cceconf in varchar2, p_TipoPag  in varchar2 default null, p_IdPaga in number default null, p_Quadro in varchar2 default null) return typ_tb_ctb_ce_composicao pipelined as
    v_dados              typ_ctb_ce_composicao;
    v_cconceitoplanocont varchar2(1);
  begin
    v_cconceitoplanocont  := nvl(parametro_string('CCONCEITO_PLANO_CONT'),'C');
    for mensalidades in (select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro is null
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga)) >= p_DataInicio
                            and decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga)) < p_DataFim + 1
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '0'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga)) >= p_DataInicio
                            and decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga)) < p_DataFim + 1
                            and ((hsspaga.cpagopaga = 'N') or (hsspaga.cpagopaga = 'S' and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) > p_DataFim))
                            and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                            and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                            and ((hsspaga.dparcpaga is null) or (hsspaga.dparcpaga > p_DataFim))
                            and ((hsspaga.cflagpaga <> 'P') or ((hsspaga.cflagpaga = 'P') and (hsspaga.dgerapaga < p_DataFim + 1)))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '2'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga)) > p_DataFim
                            and (hsspaga.cpagopaga = 'S' and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim +1)
                            and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                            and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                            and ((hsspaga.dparcpaga is null) or (hsspaga.dparcpaga > p_DataFim))
                            and ((hsspaga.cflagpaga <> 'P') or ((hsspaga.cflagpaga = 'P') and (hsspaga.dgerapaga < p_DataFim + 1)))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '3'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                        and ((hsspaga.cpagopaga = 'N') or
                             (hsspaga.cpagopaga = 'S' and decode(p_cceconf,'8',nvl(dinicpaga,dgerapaga),'9',dgerapaga,'10',dgerapaga) < p_DataFim + 1 and (decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) > p_DataFim or
                              decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim + 1 and decode(p_cceconf,'8',nvl(dinicpaga,dgerapaga),'9',dgerapaga,'10',dgerapaga) > p_DataFim)))
                        and decode(p_cceconf,'8',nvl(dinicpaga,dgerapaga),'9',dgerapaga,'10',dgerapaga) < p_DataFim + 1
                        and dgerapaga < p_DataFim + 1
                        and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                        and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                        and ((hsspaga.dparcpaga is null) or (hsspaga.dparcpaga > p_DataFim))
                        and ((hsspaga.cflagpaga <> 'P') or
                            ((hsspaga.cflagpaga = 'P') and (hsspaga.dgerapaga < p_DataFim + 1)))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '4'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) >= p_DataInicio
                            and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim + 1
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '5'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and decode(p_TipoPag,'V',dvencpaga,'G',dgerapaga,'P',dpagapaga,decode(p_cceconf,'8',nvl(dinicpaga,dgerapaga),'9',dgerapaga,'10',dgerapaga)) >= p_DataInicio
                            and decode(p_TipoPag,'V',dvencpaga,'G',dgerapaga,'P',dpagapaga,decode(p_cceconf,'8',nvl(dinicpaga,dgerapaga),'9',dgerapaga,'10',dgerapaga)) < p_DataFim + 1
                            and hsspaga.cflagpaga <> 'P'
                            and hsspaga.corigpaga <> 'D'
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where (p_Quadro = '6' or p_Quadro = '10')
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga)) >= p_DataInicio
                            and decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga)) < p_DataFim + 1
                            and hsspaga.cflagpaga <> 'P'
                            and hsspaga.corigpaga <> 'D'
                            and nvl(dcancpaga,decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga))) >= decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga))
                            and nvl(dinatpaga,decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga))) >= decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '8'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and hsspaga.dcancpaga >= p_DataInicio
                            and hsspaga.dcancpaga < p_DataFim + 1
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '9'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and hsspaga.dinatpaga >= p_DataInicio
                            and hsspaga.dinatpaga < p_DataFim + 1) loop

      if ((p_Quadro is null) or (p_Quadro <> '5')) then
        --Carteirinha
        for reg in (select hsspaga.nnumepaga, hsspaga.dcredpaga data_credito,        hsspaga.nvencpaga, hsspaga.nvmenpaga,
                           hsspaga.cflagpaga,  hsspaga.cpagopaga, hsspaga.ccomppaga, hsspaga.dcancpaga, hsspaga.dinatpaga, hsspaga.dparcpaga,
                           hsspaga.dpagapaga,  hsspaga.dvencpaga, hsspaga.ndocupaga, hsspaga.dgerapaga, hsspaga.ccintpaga, hsspaga.nutitusua,
                           hsspaga.dcredpaga,  hsspaga.dinicpaga, hsspaga.dfinapaga, hsspaga.nnumeusua, hsspaga.nnumesetor, hsspaga.nenvilopg,
                           hsscarte.nnumeusua id_usuario,
                           hssusua.ntituusua id_titular,
                           hssplan.nnumeplan, hssplan.clei_plan, hssplan.ccobeplan, hssplan.ccodiplan,
                           hssplan.cdescplan, hssplan.cmodaplan, hssplan.cans_plan,
                           nvl(nvalocpaga,0) valor, to_char(null) ctipoduspg,
                           decode(p_cceconf,'8',hsspaga.dinicpaga,'9',trunc(hsspaga.dgerapaga),trunc(hsspaga.dgerapaga)) data_inicial,
                           decode(p_cceconf,'8',hsspaga.dinicpaga,'9',trunc(hsspaga.dgerapaga),trunc(hsspaga.dgerapaga)) data_final,
                           hsscpaga.norippaga id_original,
                           hsstitu.csitutitu,  hsstitu.dconttitu,  hsstitu.nnumetitu, hsstitu.dsitutitu,
                           hsstitu.nnumeconge, hsspaga.nnumeestab, hsstitu.nnumeempr, hsstitu.dvigetitu, hsstitu.cans_titu,
                           decode(nvl(hsstitu.cbenetitu,'1'),'1','B','2','B','3','C','5','5','6','F') cbenetitu, hsstitu.cbenetitu natureza_beneficiario, hsstitu.cnatutitu,
                           case when v_cconceitoplanocont = 'C' then
                                  decode(hsstitu.nnumeempr,null,'PF',decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                                when v_cconceitoplanocont = 'P' then
                                  decode(hsstitu.nnumeempr,null,decode(cnatutitu,'3','PJ','4','PJ','PF'),decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                           end tipo_pessoa,
                           nvl(hssconge.cctb_conge,'S') cctb_conge,
                           hsslopg.nnumelopg, hsslopg.cctb_lopg,hsslopg.nnumecont,
                           decode(p_cceconf,'8',nvl(hsspaga.dinicpaga,hsspaga.dgerapaga),'9',hsspaga.dgerapaga,'10',hsspaga.dgerapaga) competencia_base,
                           decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),'7',trunc(hsspaga.dgerapaga),'9',trunc(hsspaga.dgerapaga),'10',trunc(hsspaga.dgerapaga),hsspaga.dinicpaga) competencia_base_rn314,
                           5 sequencia,hsscpaga.nnumecpaga id, 'S' contabiliza, ' ' despesa, ' ' rede, ' ' tipo_despesa,
                           'Carteirinha(s)' descricao,'CPAGA' tipo_dado,
                           to_number(null) id_guia, to_number(null) id_conta, to_number(null) nnparpacon, to_date(null) data_conta, to_number(null) id_prestador,
                           to_number(null) nnumeadpr, 'A' ctrectxmen,'S' base_iss_faturamento
                      from hsspaga, hsscpaga, hsscarte, hssusua, hssplan, hsstitu, hssconge, hsslopg
                     where hsspaga.nnumepaga   = mensalidades.nnumepaga
                       and hsspaga.nnumepaga   = hsscpaga.nnumepaga
                       and hsscpaga.nnumecarte = hsscarte.nnumecarte
                       and hsscarte.nnumeusua  = hssusua.nnumeusua
                       and hssusua.nnumeplan   = hssplan.nnumeplan
                        and hsspaga.nnumelopg = hsslopg.nnumelopg
                        and hsslopg.cctb_lopg   = 'S'
                       and hssusua.nnumetitu   = hsstitu.nnumetitu
                       and hsstitu.nnumeconge  = hssconge.nnumeconge(+)) loop

        if reg.cctb_conge = 'S' then
          v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
          v_dados.SEQUENCIA              := reg.SEQUENCIA;
          v_dados.ID                     := reg.ID;
          v_dados.CONTABILIZA            := reg.CONTABILIZA;
          v_dados.DESPESA                := reg.DESPESA;
          v_dados.REDE                   := reg.REDE;
          v_dados.TIPO_DESPESA           := reg.TIPO_DESPESA;
          v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
          v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
          v_dados.CCODIPLAN              := reg.CCODIPLAN;
          v_dados.CDESCPLAN              := reg.CDESCPLAN;
          v_dados.NNUMETITU              := reg.NNUMETITU;
          v_dados.TIPO_PESSOA            := reg.TIPO_PESSOA;
          v_dados.CBENETITU              := reg.CBENETITU;
            v_dados.NATUREZA_BENEFICIARIO  := reg.NATUREZA_BENEFICIARIO;
          v_dados.CNATUTITU              := reg.CNATUTITU;
          v_dados.CMODAPLAN              := reg.CMODAPLAN;
          v_dados.VALOR                  := reg.VALOR;
          v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
          v_dados.DATA_FINAL             := reg.DATA_FINAL;
          v_dados.DATA_CREDITO           := reg.DATA_CREDITO;
          v_dados.ID_USUARIO             := reg.ID_USUARIO;
          v_dados.ID_TITULAR             := reg.ID_TITULAR;
          v_dados.NUTITUSUA              := reg.NUTITUSUA;
          v_dados.ID_ORIGINAL            := reg.ID_ORIGINAL;
          v_dados.DESCRICAO              := reg.DESCRICAO;
          v_dados.TIPO_DADO              := reg.TIPO_DADO;
          v_dados.COMPETENCIA_BASE_RN314 := reg.COMPETENCIA_BASE_RN314;
          v_dados.ID_GUIA                := reg.ID_GUIA;
          v_dados.ID_CONTA               := reg.ID_CONTA;
          v_dados.NNPARPACON             := reg.NNPARPACON;
          v_dados.DATA_CONTA             := reg.DATA_CONTA;
          v_dados.ID_PRESTADOR           := reg.ID_PRESTADOR;
          v_dados.NNUMEADPR              := reg.NNUMEADPR;
          v_dados.CTRECTXMEN             := reg.CTRECTXMEN;
          v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
          v_dados.BASE_ISS_FATURAMENTO   := reg.BASE_ISS_FATURAMENTO;
          v_dados.CCTB_CONGE             := reg.CCTB_CONGE;
          v_dados.CCTB_LOPG              := reg.CCTB_LOPG;
          v_dados.NNUMECONT              := reg.NNUMECONT;
          v_dados.CFLAGPAGA              := reg.CFLAGPAGA;
          v_dados.CPAGOPAGA              := reg.CPAGOPAGA;
          v_dados.CCOMPPAGA              := reg.CCOMPPAGA;
            v_dados.CSITUTITU              := reg.CSITUTITU;
          v_dados.CANS_PLAN              := reg.CANS_PLAN;
          v_dados.CCINTPAGA              := reg.CCINTPAGA;
          v_dados.CTIPODUSPG             := reg.CTIPODUSPG;
          v_dados.DCANCPAGA              := reg.DCANCPAGA;
          v_dados.DINATPAGA              := reg.DINATPAGA;
          v_dados.DPARCPAGA              := reg.DPARCPAGA;
          v_dados.DGERAPAGA              := reg.DGERAPAGA;
          v_dados.DPAGAPAGA              := reg.DPAGAPAGA;
          v_dados.DVENCPAGA              := reg.DVENCPAGA;
          v_dados.DCONTTITU              := reg.DCONTTITU;
          v_dados.DCREDPAGA              := reg.DCREDPAGA;
            v_dados.DSITUTITU              := reg.DSITUTITU;
            v_dados.COMPETENCIA_BASE       := reg.COMPETENCIA_BASE;
          v_dados.DINICPAGA              := reg.DINICPAGA;
          v_dados.DFINAPAGA              := reg.DFINAPAGA;
          v_dados.DVIGETITU              := reg.DVIGETITU;
          v_dados.NNUMESETOR             := reg.NNUMESETOR;
          v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
          v_dados.NNUMELOPG              := reg.NNUMELOPG;
          v_dados.NNUMECONGE             := reg.NNUMECONGE;
            v_dados.NNUMEESTAB             := reg.NNUMEESTAB;
          v_dados.NENVILOPG              := reg.NENVILOPG;
          v_dados.NNUMEUSUA              := reg.NNUMEUSUA;
          v_dados.NNUMEEMPR              := reg.NNUMEEMPR;
          v_dados.NVENCPAGA              := reg.NVENCPAGA;
          v_dados.NVMENPAGA              := reg.NVMENPAGA;
          v_dados.CANS_TITU              := reg.CANS_TITU;
            pipe row (v_dados);
          end if;
        end loop;


        for reg in (--Faltas
                    select fc.nnumeusua id_usuario,
                           nvl(fc.nvaloapaga,0) valor,
                           fc.norippaga id_original
                      from table(pkg_fatura.faltasCobradasFatura(mensalidades.nnumepaga)) fc) loop

          for faltas in (--Faltas
                         select hsspaga.nnumepaga,  hsspaga.dcredpaga data_credito,       hsspaga.nvencpaga, hsspaga.nvmenpaga,
                                hsspaga.cflagpaga,  hsspaga.cpagopaga, hsspaga.ccomppaga, hsspaga.dcancpaga, hsspaga.dinatpaga, hsspaga.dparcpaga,
                                hsspaga.dpagapaga,  hsspaga.dvencpaga, hsspaga.ndocupaga, hsspaga.dgerapaga, hsspaga.ccintpaga, hsspaga.nutitusua,
                                hsspaga.dcredpaga,  hsspaga.dinicpaga, hsspaga.dfinapaga, hsspaga.nnumeusua, hsspaga.nnumesetor, hsspaga.nenvilopg,
                                0 id_usuario,
                                hssusua.ntituusua id_titular,
                                hssplan.nnumeplan, hssplan.clei_plan, hssplan.ccobeplan, hssplan.ccodiplan,
                                hssplan.cdescplan, hssplan.cmodaplan, hssplan.cans_plan,
                                0 valor,to_char(null) ctipoduspg,
                                decode(p_cceconf,'8',hsspaga.dinicpaga,'9',trunc(hsspaga.dgerapaga),trunc(hsspaga.dgerapaga)) data_inicial,
                                decode(p_cceconf,'8',hsspaga.dinicpaga,'9',trunc(hsspaga.dgerapaga),trunc(hsspaga.dgerapaga)) data_final,
                                0 id_original,
                                hsstitu.csitutitu,  hsstitu.dconttitu,  hsstitu.nnumetitu, hsstitu.dsitutitu,
                                hsstitu.nnumeconge, hsspaga.nnumeestab, hsstitu.nnumeempr, hsstitu.dvigetitu, hsstitu.cans_titu,
                                decode(nvl(hsstitu.cbenetitu,'1'),'1','B','2','B','3','C','5','5','6','F') cbenetitu, hsstitu.cbenetitu natureza_beneficiario, hsstitu.cnatutitu,
                                case when v_cconceitoplanocont = 'C' then
                                       decode(hsstitu.nnumeempr,null,'PF',decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                                     when v_cconceitoplanocont = 'P' then
                                       decode(hsstitu.nnumeempr,null,decode(cnatutitu,'3','PJ','4','PJ','PF'),decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                                end tipo_pessoa,
                                nvl(hssconge.cctb_conge,'S') cctb_conge,
                                hsslopg.nnumelopg, hsslopg.cctb_lopg,hsslopg.nnumecont,
                                decode(p_cceconf,'8',nvl(hsspaga.dinicpaga,hsspaga.dgerapaga),'9',hsspaga.dgerapaga,'10',hsspaga.dgerapaga) competencia_base,
                                decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),'7',trunc(hsspaga.dgerapaga),'9',trunc(hsspaga.dgerapaga),'10',trunc(hsspaga.dgerapaga),hsspaga.dinicpaga) competencia_base_rn314,
                                6 sequencia,0 id, 'S' contabiliza, ' ' despesa, ' ' rede, ' ' tipo_despesa,
                                'Faltas em consultas agendadas' DESCRICAO,'APAGA' tipo_dado,
                                to_number(null) id_guia, to_number(null) ID_CONTA, to_number(null) nnparpacon, to_date(null) data_conta, to_number(null) id_prestador,
                                to_number(null) nnumeadpr, 'A' ctrectxmen, 'S' base_iss_faturamento
                           from hsspaga, hssusua, hssplan, hsstitu, hssconge, hsslopg
                          where hsspaga.nnumepaga   = mensalidades.nnumepaga
                            and reg.id_usuario  = hssusua.nnumeusua
                            and hssusua.nnumeplan   = hssplan.nnumeplan
                            and hsspaga.nnumelopg   = hsslopg.nnumelopg
                            and hsslopg.cctb_lopg   = 'S'
                            and hssusua.nnumetitu   = hsstitu.nnumetitu
                            and hsstitu.nnumeconge  = hssconge.nnumeconge(+)) loop


            if faltas.cctb_conge = 'S' then
              v_dados.NNUMEPAGA              := faltas.NNUMEPAGA;
              v_dados.SEQUENCIA              := faltas.SEQUENCIA;
              v_dados.ID                     := faltas.ID;
              v_dados.CONTABILIZA            := faltas.CONTABILIZA;
              v_dados.DESPESA                := faltas.DESPESA;
              v_dados.REDE                   := faltas.REDE;
              v_dados.TIPO_DESPESA           := faltas.TIPO_DESPESA;
              v_dados.CLEI_PLAN              := faltas.CLEI_PLAN;
              v_dados.CCOBEPLAN              := faltas.CCOBEPLAN;
              v_dados.CCODIPLAN              := faltas.CCODIPLAN;
              v_dados.CDESCPLAN              := faltas.CDESCPLAN;
              v_dados.NNUMETITU              := faltas.NNUMETITU;
              v_dados.TIPO_PESSOA            := faltas.TIPO_PESSOA;
              v_dados.CBENETITU              := faltas.CBENETITU;
              v_dados.NATUREZA_BENEFICIARIO  := faltas.NATUREZA_BENEFICIARIO;
              v_dados.CNATUTITU              := faltas.CNATUTITU;
              v_dados.CMODAPLAN              := faltas.CMODAPLAN;
              v_dados.VALOR                  := reg.VALOR;
              v_dados.DATA_INICIAL           := faltas.DATA_INICIAL;
              v_dados.DATA_FINAL             := faltas.DATA_FINAL;
              v_dados.DATA_CREDITO           := faltas.DATA_CREDITO;
              v_dados.ID_USUARIO             := reg.ID_USUARIO;
              v_dados.ID_TITULAR             := faltas.ID_TITULAR;
              v_dados.NUTITUSUA              := faltas.NUTITUSUA;
              v_dados.ID_ORIGINAL            := reg.ID_ORIGINAL;
              v_dados.DESCRICAO              := faltas.DESCRICAO;
              v_dados.TIPO_DADO              := faltas.TIPO_DADO;
              v_dados.COMPETENCIA_BASE_RN314 := faltas.COMPETENCIA_BASE_RN314;
              v_dados.ID_GUIA                := faltas.ID_GUIA;
              v_dados.ID_CONTA               := faltas.ID_CONTA;
              v_dados.NNPARPACON             := faltas.NNPARPACON;
              v_dados.DATA_CONTA             := faltas.DATA_CONTA;
              v_dados.ID_PRESTADOR           := faltas.ID_PRESTADOR;
              v_dados.NNUMEADPR              := faltas.NNUMEADPR;
              v_dados.CTRECTXMEN             := faltas.CTRECTXMEN;
              v_dados.NNUMEPLAN              := faltas.NNUMEPLAN;
              v_dados.BASE_ISS_FATURAMENTO   := faltas.BASE_ISS_FATURAMENTO;
              v_dados.CCTB_CONGE             := faltas.CCTB_CONGE;
              v_dados.CCTB_LOPG              := faltas.CCTB_LOPG;
              v_dados.NNUMECONT              := faltas.NNUMECONT;
              v_dados.CFLAGPAGA              := faltas.CFLAGPAGA;
              v_dados.CPAGOPAGA              := faltas.CPAGOPAGA;
              v_dados.CCOMPPAGA              := faltas.CCOMPPAGA;
              v_dados.CSITUTITU              := faltas.CSITUTITU;
              v_dados.CANS_PLAN              := faltas.CANS_PLAN;
              v_dados.CCINTPAGA              := faltas.CCINTPAGA;
              v_dados.CTIPODUSPG             := faltas.CTIPODUSPG;
              v_dados.DCANCPAGA              := faltas.DCANCPAGA;
              v_dados.DINATPAGA              := faltas.DINATPAGA;
              v_dados.DPARCPAGA              := faltas.DPARCPAGA;
              v_dados.DGERAPAGA              := faltas.DGERAPAGA;
              v_dados.DPAGAPAGA              := faltas.DPAGAPAGA;
              v_dados.DVENCPAGA              := faltas.DVENCPAGA;
              v_dados.DCONTTITU              := faltas.DCONTTITU;
              v_dados.DCREDPAGA              := faltas.DCREDPAGA;
              v_dados.DSITUTITU              := faltas.DSITUTITU;
              v_dados.COMPETENCIA_BASE       := faltas.COMPETENCIA_BASE;
              v_dados.DINICPAGA              := faltas.DINICPAGA;
              v_dados.DFINAPAGA              := faltas.DFINAPAGA;
              v_dados.DVIGETITU              := faltas.DVIGETITU;
              v_dados.NNUMESETOR             := faltas.NNUMESETOR;
              v_dados.NDOCUPAGA              := faltas.NDOCUPAGA;
              v_dados.NNUMELOPG              := faltas.NNUMELOPG;
              v_dados.NNUMECONGE             := faltas.NNUMECONGE;
              v_dados.NNUMEESTAB             := faltas.NNUMEESTAB;
              v_dados.NENVILOPG              := faltas.NENVILOPG;
              v_dados.NNUMEUSUA              := faltas.NNUMEUSUA;
              v_dados.NNUMEEMPR              := faltas.NNUMEEMPR;
              v_dados.NVENCPAGA              := faltas.NVENCPAGA;
              v_dados.NVMENPAGA              := faltas.NVMENPAGA;
              v_dados.CANS_TITU              := faltas.CANS_TITU;
          pipe row (v_dados);
        end if;
      end loop;
        end loop;
      end if;

      for reg in (select hsspaga.nnumepaga,   ce.data_credito,       hsspaga.nvencpaga, hsspaga.nvmenpaga, hsspaga.cflagpaga,
                         hsspaga.cpagopaga,   hsspaga.ccomppaga,     hsspaga.dcancpaga, hsspaga.dinatpaga, hsspaga.dparcpaga,
                         hsspaga.dpagapaga,   hsspaga.dvencpaga,     hsspaga.ndocupaga, hsspaga.dgerapaga, hsspaga.ccintpaga,
                         hsspaga.nutitusua,   hsspaga.dcredpaga,     hsspaga.dinicpaga, hsspaga.dfinapaga, hsspaga.nnumeusua,
                         hsspaga.nnumesetor,  hsspaga.nenvilopg,     ce.id_usuario,     ce.id_titular,     hssplan.nnumeplan,
                         ce.clei_plan,   ce.ccobeplan,     hssplan.ccodiplan, hssplan.cdescplan, ce.cmodaplan,
                         hssplan.cans_plan,   round(ce.valor,2) valor,              ce.ctipoduspg,     ce.data_inicial,   ce.data_final,
                         ce.id_original,      hsstitu.csitutitu,     hsstitu.dconttitu, hsstitu.nnumetitu, hsstitu.dsitutitu,
                         hsstitu.nnumeconge,  hsspaga.nnumeestab,    hsstitu.nnumeempr, hsstitu.dvigetitu, hsstitu.cans_titu, ce.cbenetitu,
                         hsstitu.cbenetitu    natureza_beneficiario, ce.cnatutitu, ce.tipo_pessoa,    nvl(hssconge.cctb_conge,'S') cctb_conge,
                         hsslopg.nnumelopg,   hsslopg.cctb_lopg,     hsslopg.nnumecont, decode(p_cceconf,'8',nvl(hsspaga.dinicpaga,hsspaga.dgerapaga),'9',hsspaga.dgerapaga,'10',hsspaga.dgerapaga) competencia_base,
                         ce.competencia_base_rn314,                 ce.sequencia,      ce.id,             ce.contabiliza,
                         ce.despesa,          ce.rede,               ce.tipo_despesa,   ce.descricao,      ce.tipo_dado,
                         ce.id_guia,          ce.id_conta,           ce.nnparpacon,     ce.data_conta,     ce.id_prestador,
                         ce.nnumeadpr,        ce.ctrectxmen,         ce.base_iss_faturamento, ce.forma_pagamento
                    from ctb_ce_composicao ce, hsspaga, hssplan, hsstitu, hssconge, hsslopg
                   where hsspaga.nnumepaga   = mensalidades.nnumepaga
                        and ce.nnumepaga = hsspaga.nnumepaga
                     and ce.nnumeplan        = hssplan.nnumeplan
                        and hsspaga.nnumelopg = hsslopg.nnumelopg
                        and hsslopg.cctb_lopg   = 'S'
                     and hsspaga.nnumetitu   = hsstitu.nnumetitu
                        and hsstitu.nnumeconge = hssconge.nnumeconge(+)
                     and sequencia in (9,12,10)) loop

        if reg.cctb_conge = 'S' then
          v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
          v_dados.SEQUENCIA              := reg.SEQUENCIA;
          v_dados.ID                     := reg.ID;
          v_dados.CONTABILIZA            := reg.CONTABILIZA;
          v_dados.DESPESA                := reg.DESPESA;
          v_dados.REDE                   := reg.REDE;
          v_dados.TIPO_DESPESA           := reg.TIPO_DESPESA;
          v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
          v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
          v_dados.CCODIPLAN              := reg.CCODIPLAN;
          v_dados.CDESCPLAN              := reg.CDESCPLAN;
          v_dados.NNUMETITU              := reg.NNUMETITU;
          v_dados.TIPO_PESSOA            := reg.TIPO_PESSOA;
          v_dados.CBENETITU              := reg.CBENETITU;
          v_dados.NATUREZA_BENEFICIARIO  := reg.NATUREZA_BENEFICIARIO;
          v_dados.CNATUTITU              := reg.CNATUTITU;
          v_dados.CMODAPLAN              := reg.CMODAPLAN;
          v_dados.VALOR                  := reg.VALOR;
          v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
          v_dados.DATA_FINAL             := reg.DATA_FINAL;
          v_dados.DATA_CREDITO           := reg.DATA_CREDITO;
          v_dados.ID_USUARIO             := reg.ID_USUARIO;
          v_dados.ID_TITULAR             := reg.ID_TITULAR;
          v_dados.NUTITUSUA              := reg.NUTITUSUA;
          v_dados.ID_ORIGINAL            := reg.ID_ORIGINAL;
          v_dados.DESCRICAO              := reg.DESCRICAO;
          v_dados.TIPO_DADO              := reg.TIPO_DADO;
          v_dados.COMPETENCIA_BASE_RN314 := reg.COMPETENCIA_BASE_RN314;
          v_dados.ID_GUIA                := reg.ID_GUIA;
          v_dados.ID_CONTA               := reg.ID_CONTA;
          v_dados.NNPARPACON             := reg.NNPARPACON;
          v_dados.DATA_CONTA             := reg.DATA_CONTA;
          v_dados.ID_PRESTADOR           := reg.ID_PRESTADOR;
          v_dados.NNUMEADPR              := reg.NNUMEADPR;
          v_dados.CTRECTXMEN             := reg.CTRECTXMEN;
          v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
          v_dados.BASE_ISS_FATURAMENTO   := reg.BASE_ISS_FATURAMENTO;
          v_dados.CCTB_CONGE             := reg.CCTB_CONGE;
          v_dados.CCTB_LOPG              := reg.CCTB_LOPG;
          v_dados.NNUMECONT              := reg.NNUMECONT;
          v_dados.CFLAGPAGA              := reg.CFLAGPAGA;
          v_dados.CPAGOPAGA              := reg.CPAGOPAGA;
          v_dados.CCOMPPAGA              := reg.CCOMPPAGA;
          v_dados.CSITUTITU              := reg.CSITUTITU;
          v_dados.CANS_PLAN              := reg.CANS_PLAN;
          v_dados.CCINTPAGA              := reg.CCINTPAGA;
          v_dados.CTIPODUSPG             := reg.CTIPODUSPG;
          v_dados.DCANCPAGA              := reg.DCANCPAGA;
          v_dados.DINATPAGA              := reg.DINATPAGA;
          v_dados.DPARCPAGA              := reg.DPARCPAGA;
          v_dados.DGERAPAGA              := reg.DGERAPAGA;
          v_dados.DPAGAPAGA              := reg.DPAGAPAGA;
          v_dados.DVENCPAGA              := reg.DVENCPAGA;
          v_dados.DCONTTITU              := reg.DCONTTITU;
          v_dados.DCREDPAGA              := reg.DCREDPAGA;
          v_dados.DSITUTITU              := reg.DSITUTITU;
          v_dados.COMPETENCIA_BASE       := reg.COMPETENCIA_BASE;
          v_dados.DINICPAGA              := reg.DINICPAGA;
          v_dados.DFINAPAGA              := reg.DFINAPAGA;
          v_dados.DVIGETITU              := reg.DVIGETITU;
          v_dados.NNUMESETOR             := reg.NNUMESETOR;
          v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
          v_dados.NNUMELOPG              := reg.NNUMELOPG;
          v_dados.NNUMECONGE             := reg.NNUMECONGE;
          v_dados.NNUMEESTAB             := reg.NNUMEESTAB;
          v_dados.NENVILOPG              := reg.NENVILOPG;
          v_dados.NNUMEUSUA              := reg.NNUMEUSUA;
          v_dados.NNUMEEMPR              := reg.NNUMEEMPR;
          v_dados.NVENCPAGA              := reg.NVENCPAGA;
          v_dados.NVMENPAGA              := reg.NVMENPAGA;
          v_dados.CANS_TITU              := reg.CANS_TITU;
          v_dados.FORMA_PAGAMENTO        := reg.FORMA_PAGAMENTO;
          pipe row (v_dados);
        end if;
      end loop;
    end loop;
  end Fun_Comp_Copart;

  function Fun_Comp_Outras_Receitas(p_DataInicio in Date , p_DataFim in Date, p_cceconf in varchar2, p_TipoPag  in varchar2 default null, p_IdPaga in number default null, p_Quadro in varchar2 default null) return typ_tb_ctb_ce_composicao pipelined as
  v_dados              typ_ctb_ce_composicao;
  v_cconceitoplanocont varchar2(1);
  begin
    v_cconceitoplanocont  := nvl(parametro_string('CCONCEITO_PLANO_CONT'),'C');
    for mensalidades in (select hsspaga.nnumepaga
                           from hsspaga
                         where  p_Quadro is null
                           and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                           and decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga)) >= p_DataInicio
                           and decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga)) < p_DataFim + 1
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '0'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga)) >= p_DataInicio
                            and decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga)) < p_DataFim + 1
                            and ((hsspaga.cpagopaga = 'N') or (hsspaga.cpagopaga = 'S' and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) > p_DataFim))
                            and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                            and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                            and ((hsspaga.dparcpaga is null) or (hsspaga.dparcpaga > p_DataFim))
                            and ((hsspaga.cflagpaga <> 'P') or ((hsspaga.cflagpaga = 'P') and (hsspaga.dgerapaga < p_DataFim + 1)))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '2'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga)) > p_DataFim
                            and (hsspaga.cpagopaga = 'S' and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim +1)
                            and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                            and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                            and ((hsspaga.dparcpaga is null) or (hsspaga.dparcpaga > p_DataFim))
                            and ((hsspaga.cflagpaga <> 'P') or ((hsspaga.cflagpaga = 'P') and (hsspaga.dgerapaga < p_DataFim + 1)))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '3'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and ((hsspaga.cpagopaga = 'N') or
                                 (hsspaga.cpagopaga = 'S' and decode(p_cceconf,'8',nvl(dinicpaga,dgerapaga),'9',dgerapaga,'10',dgerapaga) < p_DataFim + 1 and (decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) > p_DataFim or
                                  decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim + 1 and decode(p_cceconf,'8',nvl(dinicpaga,dgerapaga),'9',dgerapaga,'10',dgerapaga) > p_DataFim)))
                            and decode(p_cceconf,'8',nvl(dinicpaga,dgerapaga),'9',dgerapaga,'10',dgerapaga) < p_DataFim + 1
                            and dgerapaga < p_DataFim + 1
                            and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                            and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                            and ((hsspaga.dparcpaga is null) or (hsspaga.dparcpaga > p_DataFim))
                            and ((hsspaga.cflagpaga <> 'P') or
                                 ((hsspaga.cflagpaga = 'P') and (hsspaga.dgerapaga < p_DataFim + 1) ))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '4'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) >= p_DataInicio
                            and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim + 1
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where (p_Quadro = '6' or p_Quadro = '10')
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga)) >= p_DataInicio
                            and decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga)) < p_DataFim + 1
                        and hsspaga.cflagpaga <> 'P'
                        and hsspaga.corigpaga <> 'D'
                            and (hsspaga.dcancpaga is null or hsspaga.dcancpaga >= decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga)))
                            and (hsspaga.dinatpaga is null or hsspaga.dinatpaga >= decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga)))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '8'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and hsspaga.dcancpaga >= p_DataInicio
                            and hsspaga.dcancpaga < p_DataFim + 1
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '9'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and hsspaga.dinatpaga >= p_DataInicio
                            and hsspaga.dinatpaga < p_DataFim + 1) loop

      --Receita com Despesa Bancária
      for reg in (select hsspaga.nnumepaga, hsspaga.dcredpaga data_credito,       hsspaga.nvencpaga, hsspaga.nvmenpaga,
                         hsspaga.cflagpaga, hsspaga.cpagopaga, hsspaga.ccomppaga, hsspaga.dcancpaga, hsspaga.dinatpaga, hsspaga.dparcpaga,
                         hsspaga.dpagapaga, hsspaga.dvencpaga, hsspaga.ndocupaga, hsspaga.dgerapaga, hsspaga.ccintpaga, hsspaga.nutitusua,
                         hsspaga.dcredpaga, hsspaga.dinicpaga, hsspaga.dfinapaga, hsspaga.nnumeusua, hsspaga.nnumesetor, hsspaga.nenvilopg,
                         hsspaga.nnumeusua id_usuario,
                         hsspaga.nnumeusua id_titular,
                         hssplan.nnumeplan, hssplan.clei_plan, hssplan.ccobeplan, hssplan.ccodiplan,
                         hssplan.cdescplan, hssplan.cmodaplan, hssplan.cans_plan,
                         nvl(hsspaga.ndbanpaga,0) valor,to_char(null) ctipoduspg,
                         decode(p_cceconf,'8',hsspaga.dinicpaga,'9',trunc(hsspaga.dgerapaga),trunc(hsspaga.dgerapaga)) data_inicial,
                         decode(p_cceconf,'8',hsspaga.dinicpaga,'9',trunc(hsspaga.dgerapaga),trunc(hsspaga.dgerapaga)) data_final,
                         0 id_original,
                         hsstitu.csitutitu,  hsstitu.dconttitu,  hsstitu.nnumetitu, hsstitu.dsitutitu,
                         hsstitu.nnumeconge, hsspaga.nnumeestab, hsstitu.nnumeempr, hsstitu.dvigetitu, hsstitu.cans_titu,
                         decode(nvl(hsstitu.cbenetitu,'1'),'1','B','2','B','3','C','5','5','6','F') cbenetitu, hsstitu.cbenetitu natureza_beneficiario, hsstitu.cnatutitu,
                         case when v_cconceitoplanocont = 'C' then
                                decode(hsstitu.nnumeempr,null,'PF',decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                              when v_cconceitoplanocont = 'P' then
                                decode(hsstitu.nnumeempr,null,decode(cnatutitu,'3','PJ','4','PJ','PF'),decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                         end tipo_pessoa,
                         nvl(hssconge.cctb_conge,'S') cctb_conge,
                         hsslopg.nnumelopg, hsslopg.cctb_lopg,hsslopg.nnumecont,
                         decode(p_cceconf,'8',nvl(hsspaga.dinicpaga,hsspaga.dgerapaga),'9',hsspaga.dgerapaga,'10',hsspaga.dgerapaga) competencia_base,
                         decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),'7',trunc(hsspaga.dgerapaga),'9',trunc(hsspaga.dgerapaga),'10',trunc(hsspaga.dgerapaga),hsspaga.dinicpaga) competencia_base_rn314,
                         8 sequencia,0 id, 'S' contabiliza, ' ' despesa, ' ' rede, ' ' tipo_despesa,
                         'Despesa bancária' descricao,'NDBAN' tipo_dado,
                         to_number(null) id_guia, to_number(null) id_conta, to_number(null) nnparpacon, to_date(null) data_conta, to_number(null) id_prestador,
                         to_number(null) nnumeadpr, 'A' ctrectxmen, 'S' base_iss_faturamento
                    from hsspaga, hsstitu, hssplan, hssconge, hsslopg
                   where hsspaga.nnumepaga   = mensalidades.nnumepaga
                        and hsspaga.nnumelopg = hsslopg.nnumelopg
                        and hsslopg.cctb_lopg   = 'S'
                     and hsspaga.nnumetitu   = hsstitu.nnumetitu
                        and hsstitu.nnumeconge = hssconge.nnumeconge(+)
                     and hsstitu.nnumeplan   = hssplan.nnumeplan
                     and ndbanpaga <> 0) loop

        if reg.cctb_conge = 'S' then
          v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
          v_dados.SEQUENCIA              := reg.SEQUENCIA;
          v_dados.ID                     := reg.ID;
          v_dados.CONTABILIZA            := reg.CONTABILIZA;
          v_dados.DESPESA                := reg.DESPESA;
          v_dados.REDE                   := reg.REDE;
          v_dados.TIPO_DESPESA           := reg.TIPO_DESPESA;
          v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
          v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
          v_dados.CCODIPLAN              := reg.CCODIPLAN;
          v_dados.CDESCPLAN              := reg.CDESCPLAN;
          v_dados.NNUMETITU              := reg.NNUMETITU;
          v_dados.TIPO_PESSOA            := reg.TIPO_PESSOA;
          v_dados.CBENETITU              := reg.CBENETITU;
          v_dados.NATUREZA_BENEFICIARIO  := reg.NATUREZA_BENEFICIARIO;
          v_dados.CNATUTITU              := reg.CNATUTITU;
          v_dados.CMODAPLAN              := reg.CMODAPLAN;
          v_dados.VALOR                  := reg.VALOR;
          v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
          v_dados.DATA_FINAL             := reg.DATA_FINAL;
          v_dados.DATA_CREDITO           := reg.DATA_CREDITO;
          v_dados.ID_USUARIO             := reg.ID_USUARIO;
          v_dados.ID_TITULAR             := reg.ID_TITULAR;
          v_dados.NUTITUSUA              := reg.NUTITUSUA;
          v_dados.ID_ORIGINAL            := reg.ID_ORIGINAL;
          v_dados.DESCRICAO              := reg.DESCRICAO;
          v_dados.TIPO_DADO              := reg.TIPO_DADO;
          v_dados.COMPETENCIA_BASE_RN314 := reg.COMPETENCIA_BASE_RN314;
          v_dados.ID_GUIA                := reg.ID_GUIA;
          v_dados.ID_CONTA               := reg.ID_CONTA;
          v_dados.NNPARPACON             := reg.NNPARPACON;
          v_dados.DATA_CONTA             := reg.DATA_CONTA;
          v_dados.ID_PRESTADOR           := reg.ID_PRESTADOR;
          v_dados.NNUMEADPR              := reg.NNUMEADPR;
          v_dados.CTRECTXMEN             := reg.CTRECTXMEN;
          v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
          v_dados.BASE_ISS_FATURAMENTO   := reg.BASE_ISS_FATURAMENTO;
          v_dados.CCTB_CONGE             := reg.CCTB_CONGE;
          v_dados.CCTB_LOPG              := reg.CCTB_LOPG;
          v_dados.NNUMECONT              := reg.NNUMECONT;
          v_dados.CFLAGPAGA              := reg.CFLAGPAGA;
          v_dados.CPAGOPAGA              := reg.CPAGOPAGA;
          v_dados.CCOMPPAGA              := reg.CCOMPPAGA;
          v_dados.CSITUTITU              := reg.CSITUTITU;
          v_dados.CANS_PLAN              := reg.CANS_PLAN;
          v_dados.CCINTPAGA              := reg.CCINTPAGA;
          v_dados.CTIPODUSPG             := reg.CTIPODUSPG;
          v_dados.DCANCPAGA              := reg.DCANCPAGA;
          v_dados.DINATPAGA              := reg.DINATPAGA;
          v_dados.DPARCPAGA              := reg.DPARCPAGA;
          v_dados.DGERAPAGA              := reg.DGERAPAGA;
          v_dados.DPAGAPAGA              := reg.DPAGAPAGA;
          v_dados.DVENCPAGA              := reg.DVENCPAGA;
          v_dados.DCONTTITU              := reg.DCONTTITU;
          v_dados.DCREDPAGA              := reg.DCREDPAGA;
          v_dados.DSITUTITU              := reg.DSITUTITU;
          v_dados.COMPETENCIA_BASE       := reg.COMPETENCIA_BASE;
          v_dados.DINICPAGA              := reg.DINICPAGA;
          v_dados.DFINAPAGA              := reg.DFINAPAGA;
          v_dados.DVIGETITU              := reg.DVIGETITU;
          v_dados.NNUMESETOR             := reg.NNUMESETOR;
          v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
          v_dados.NNUMELOPG              := reg.NNUMELOPG;
          v_dados.NNUMECONGE             := reg.NNUMECONGE;
          v_dados.NNUMEESTAB             := reg.NNUMEESTAB;
          v_dados.NENVILOPG              := reg.NENVILOPG;
          v_dados.NNUMEUSUA              := reg.NNUMEUSUA;
          v_dados.NNUMEEMPR              := reg.NNUMEEMPR;
          v_dados.NVENCPAGA              := reg.NVENCPAGA;
          v_dados.NVMENPAGA              := reg.NVMENPAGA;
          v_dados.CANS_TITU              := reg.CANS_TITU;
          pipe row (v_dados);
        end if;
      end loop;

      --Taxas Astromig - Vitallis
      for reg in (select hsspaga.nnumepaga,  hsspaga.dcredpaga data_credito,      hsspaga.nvencpaga, hsspaga.nvmenpaga,
                         hsspaga.cflagpaga, hsspaga.cpagopaga, hsspaga.ccomppaga, hsspaga.dcancpaga, hsspaga.dinatpaga, hsspaga.dparcpaga,
                         hsspaga.dpagapaga, hsspaga.dvencpaga, hsspaga.ndocupaga, hsspaga.dgerapaga, hsspaga.ccintpaga, hsspaga.nutitusua,
                         hsspaga.dcredpaga, hsspaga.dinicpaga, hsspaga.dfinapaga, hsspaga.nnumeusua, hsspaga.nnumesetor, hsspaga.nenvilopg,
                         hsspaga.nnumeusua id_usuario,
                         hsspaga.nnumeusua id_titular,
                         hssplan.nnumeplan, hssplan.clei_plan, hssplan.ccobeplan, hssplan.ccodiplan,
                         hssplan.cdescplan, hssplan.cmodaplan, hssplan.cans_plan,
                         (nvl(hsspaga.nimpopaga,0) + nvl(hsspaga.ntxsspaga,0) + nvl(hsspaga.ntxrmpaga,0)) valor, to_char(null) ctipoduspg,
                         decode(p_cceconf,'8',hsspaga.dinicpaga,'9',trunc(hsspaga.dgerapaga),trunc(hsspaga.dgerapaga)) data_inicial,
                         decode(p_cceconf,'8',hsspaga.dinicpaga,'9',trunc(hsspaga.dgerapaga),trunc(hsspaga.dgerapaga)) data_final,
                         0 id_original,
                         hsstitu.csitutitu,  hsstitu.dconttitu,  hsstitu.nnumetitu, hsstitu.dsitutitu,
                         hsstitu.nnumeconge, hsspaga.nnumeestab, hsstitu.nnumeempr, hsstitu.dvigetitu, hsstitu.cans_titu,
                         decode(nvl(hsstitu.cbenetitu,'1'),'1','B','2','B','3','C','5','5','6','F') cbenetitu, hsstitu.cbenetitu natureza_beneficiario, hsstitu.cnatutitu,
                         case when v_cconceitoplanocont = 'C' then
                                decode(hsstitu.nnumeempr,null,'PF',decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                              when v_cconceitoplanocont = 'P' then
                                decode(hsstitu.nnumeempr,null,decode(cnatutitu,'3','PJ','4','PJ','PF'),decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                         end tipo_pessoa,
                         nvl(hssconge.cctb_conge,'S') cctb_conge,
                         hsslopg.nnumelopg, hsslopg.cctb_lopg,hsslopg.nnumecont,
                         decode(p_cceconf,'8',nvl(hsspaga.dinicpaga,hsspaga.dgerapaga),'9',hsspaga.dgerapaga,'10',hsspaga.dgerapaga) competencia_base,
                         decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),'7',trunc(hsspaga.dgerapaga),'9',trunc(hsspaga.dgerapaga),'10',trunc(hsspaga.dgerapaga),hsspaga.dinicpaga) competencia_base_rn314,
                         11 sequencia,0 id, 'S' contabiliza, ' ' despesa, ' ' rede, ' ' tipo_despesa,
                         'Taxas astromig' descricao,'ASTRO' tipo_dado,
                         to_number(null) id_guia, to_number(null) id_conta, to_number(null) nnparpacon, to_date(null) data_conta, to_number(null) id_prestador,
                         to_number(null) nnumeadpr, 'A' ctrectxmen, 'S' base_iss_faturamento
                    from hsspaga, hsstitu, hssplan, hssconge, hsslopg
                   where hsspaga.nnumepaga   = mensalidades.nnumepaga
                     and hsspaga.nnumelopg   = hsslopg.nnumelopg
                     and hsslopg.cctb_lopg   = 'S'
                     and hsstitu.nnumeconge  = hssconge.nnumeconge(+)
                     and hsspaga.nnumetitu   = hsstitu.nnumetitu
                     and hsstitu.nnumeplan   = hssplan.nnumeplan
                     and (nvl(nimpopaga,0) + nvl(ntxsspaga,0) + nvl(ntxrmpaga,0)) > 0) loop

        if reg.cctb_conge = 'S' then
          v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
          v_dados.SEQUENCIA              := reg.SEQUENCIA;
          v_dados.ID                     := reg.ID;
          v_dados.CONTABILIZA            := reg.CONTABILIZA;
          v_dados.DESPESA                := reg.DESPESA;
          v_dados.REDE                   := reg.REDE;
          v_dados.TIPO_DESPESA           := reg.TIPO_DESPESA;
          v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
          v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
          v_dados.CCODIPLAN              := reg.CCODIPLAN;
          v_dados.CDESCPLAN              := reg.CDESCPLAN;
          v_dados.NNUMETITU              := reg.NNUMETITU;
          v_dados.TIPO_PESSOA            := reg.TIPO_PESSOA;
          v_dados.CBENETITU              := reg.CBENETITU;
          v_dados.NATUREZA_BENEFICIARIO  := reg.NATUREZA_BENEFICIARIO;
          v_dados.CNATUTITU              := reg.CNATUTITU;
          v_dados.CMODAPLAN              := reg.CMODAPLAN;
          v_dados.VALOR                  := reg.VALOR;
          v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
          v_dados.DATA_FINAL             := reg.DATA_FINAL;
          v_dados.DATA_CREDITO           := reg.DATA_CREDITO;
          v_dados.ID_USUARIO             := reg.ID_USUARIO;
          v_dados.ID_TITULAR             := reg.ID_TITULAR;
          v_dados.NUTITUSUA              := reg.NUTITUSUA;
          v_dados.ID_ORIGINAL            := reg.ID_ORIGINAL;
          v_dados.DESCRICAO              := reg.DESCRICAO;
          v_dados.TIPO_DADO              := reg.TIPO_DADO;
          v_dados.COMPETENCIA_BASE_RN314 := reg.COMPETENCIA_BASE_RN314;
          v_dados.ID_GUIA                := reg.ID_GUIA;
          v_dados.ID_CONTA               := reg.ID_CONTA;
          v_dados.NNPARPACON             := reg.NNPARPACON;
          v_dados.DATA_CONTA             := reg.DATA_CONTA;
          v_dados.ID_PRESTADOR           := reg.ID_PRESTADOR;
          v_dados.NNUMEADPR              := reg.NNUMEADPR;
          v_dados.CTRECTXMEN             := reg.CTRECTXMEN;
          v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
          v_dados.BASE_ISS_FATURAMENTO   := reg.BASE_ISS_FATURAMENTO;
          v_dados.CCTB_CONGE             := reg.CCTB_CONGE;
          v_dados.CCTB_LOPG              := reg.CCTB_LOPG;
          v_dados.NNUMECONT              := reg.NNUMECONT;
          v_dados.CFLAGPAGA              := reg.CFLAGPAGA;
          v_dados.CPAGOPAGA              := reg.CPAGOPAGA;
          v_dados.CCOMPPAGA              := reg.CCOMPPAGA;
          v_dados.CSITUTITU              := reg.CSITUTITU;
          v_dados.CANS_PLAN              := reg.CANS_PLAN;
          v_dados.CCINTPAGA              := reg.CCINTPAGA;
          v_dados.CTIPODUSPG             := reg.CTIPODUSPG;
          v_dados.DCANCPAGA              := reg.DCANCPAGA;
          v_dados.DINATPAGA              := reg.DINATPAGA;
          v_dados.DPARCPAGA              := reg.DPARCPAGA;
          v_dados.DGERAPAGA              := reg.DGERAPAGA;
          v_dados.DPAGAPAGA              := reg.DPAGAPAGA;
          v_dados.DVENCPAGA              := reg.DVENCPAGA;
          v_dados.DCONTTITU              := reg.DCONTTITU;
          v_dados.DCREDPAGA              := reg.DCREDPAGA;
          v_dados.DSITUTITU              := reg.DSITUTITU;
          v_dados.COMPETENCIA_BASE       := reg.COMPETENCIA_BASE;
          v_dados.DINICPAGA              := reg.DINICPAGA;
          v_dados.DFINAPAGA              := reg.DFINAPAGA;
          v_dados.DVIGETITU              := reg.DVIGETITU;
          v_dados.NNUMESETOR             := reg.NNUMESETOR;
          v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
          v_dados.NNUMELOPG              := reg.NNUMELOPG;
          v_dados.NNUMECONGE             := reg.NNUMECONGE;
          v_dados.NNUMEESTAB             := reg.NNUMEESTAB;
          v_dados.NENVILOPG              := reg.NENVILOPG;
          v_dados.NNUMEUSUA              := reg.NNUMEUSUA;
          v_dados.NNUMEEMPR              := reg.NNUMEEMPR;
          v_dados.NVENCPAGA              := reg.NVENCPAGA;
          v_dados.NVMENPAGA              := reg.NVMENPAGA;
          v_dados.CANS_TITU              := reg.CANS_TITU;
          pipe row (v_dados);
        end if;
      end loop;

      if ( (p_Quadro is null) or (p_Quadro = '4') ) then
        --Juros/Multa Embutido no Parcelamento
        for reg in (select hsspaga.nnumepaga, hsspaga.dcredpaga data_credito,        hsspaga.nvencpaga, hsspaga.nvmenpaga,
                           hsspaga.cflagpaga,  hsspaga.cpagopaga, hsspaga.ccomppaga, hsspaga.dcancpaga, hsspaga.dinatpaga, hsspaga.dparcpaga,
                           hsspaga.dpagapaga,  hsspaga.dvencpaga, hsspaga.ndocupaga, hsspaga.dgerapaga, hsspaga.ccintpaga, hsspaga.nutitusua,
                           hsspaga.dcredpaga,  hsspaga.dinicpaga, hsspaga.dfinapaga, hsspaga.nnumeusua, hsspaga.nnumesetor, hsspaga.nenvilopg,
                           hsspaga.nnumeusua id_usuario,
                           hsspaga.nnumeusua id_titular,
                           hssplan.nnumeplan, hssplan.clei_plan, hssplan.ccobeplan, hssplan.ccodiplan,
                           hssplan.cdescplan, hssplan.cmodaplan, hssplan.cans_plan,
                           nvl(hsspaga.njurepaga,0) + nvl(hsspaga.nmulepaga,0) + nvl(hsspaga.ncorepaga,0) valor,to_char(null) ctipoduspg,
                           decode(p_cceconf,'8',hsspaga.dinicpaga,'9',trunc(hsspaga.dgerapaga),trunc(hsspaga.dgerapaga)) data_inicial,
                           decode(p_cceconf,'8',hsspaga.dinicpaga,'9',trunc(hsspaga.dgerapaga),trunc(hsspaga.dgerapaga)) data_final,
                            0 id_original,
                           hsstitu.csitutitu,  hsstitu.dconttitu,  hsstitu.nnumetitu, hsstitu.dsitutitu,
                           hsstitu.nnumeconge, hsspaga.nnumeestab, hsstitu.nnumeempr, hsstitu.dvigetitu, hsstitu.cans_titu,
                           decode(nvl(hsstitu.cbenetitu,'1'),'1','B','2','B','3','C','5','5','6','F') cbenetitu, hsstitu.cbenetitu natureza_beneficiario, hsstitu.cnatutitu,
                           case when v_cconceitoplanocont = 'C' then
                                  decode(hsstitu.nnumeempr,null,'PF',decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                                when v_cconceitoplanocont = 'P' then
                                  decode(hsstitu.nnumeempr,null,decode(cnatutitu,'3','PJ','4','PJ','PF'),decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                           end tipo_pessoa,
                           nvl(hssconge.cctb_conge,'S') cctb_conge,
                           hsslopg.nnumelopg, hsslopg.cctb_lopg,hsslopg.nnumecont,
                           decode(p_cceconf,'8',nvl(hsspaga.dinicpaga,hsspaga.dgerapaga),'9',hsspaga.dgerapaga,'10',hsspaga.dgerapaga) competencia_base,
                           decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),'7',trunc(hsspaga.dgerapaga),'9',trunc(hsspaga.dgerapaga),'10',trunc(hsspaga.dgerapaga),hsspaga.dinicpaga) competencia_base_rn314,
                           13 sequencia,-1 id, 'S' contabiliza, ' ' despesa, ' ' rede, ' ' tipo_despesa,
                           'Juros/multa embutido' descricao,'JUROS' tipo_dado,
                           to_number(null) id_guia, to_number(null) id_conta, to_number(null) nnparpacon, to_date(null) data_conta, to_number(null) id_prestador,
                           to_number(null) nnumeadpr, 'A' ctrectxmen, 'S' base_iss_faturamento
                      from hsspaga, hsstitu, hssplan, hssconge, hsslopg
                     where hsspaga.nnumepaga   = mensalidades.nnumepaga
                        and hsspaga.nnumelopg = hsslopg.nnumelopg
                        and hsslopg.cctb_lopg   = 'S'
                       and hsspaga.nnumetitu   = hsstitu.nnumetitu
                        and hsstitu.nnumeconge = hssconge.nnumeconge(+)
                       and hsstitu.nnumeplan   = hssplan.nnumeplan
                       and nvl(njurepaga,0) + nvl(nmulepaga,0) + nvl(ncorepaga,0) <> 0) loop

        if reg.cctb_conge = 'S' then
          v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
          v_dados.SEQUENCIA              := reg.SEQUENCIA;
          v_dados.ID                     := reg.ID;
          v_dados.CONTABILIZA            := reg.CONTABILIZA;
          v_dados.DESPESA                := reg.DESPESA;
          v_dados.REDE                   := reg.REDE;
          v_dados.TIPO_DESPESA           := reg.TIPO_DESPESA;
          v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
          v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
          v_dados.CCODIPLAN              := reg.CCODIPLAN;
          v_dados.CDESCPLAN              := reg.CDESCPLAN;
          v_dados.NNUMETITU              := reg.NNUMETITU;
          v_dados.TIPO_PESSOA            := reg.TIPO_PESSOA;
          v_dados.CBENETITU              := reg.CBENETITU;
            v_dados.NATUREZA_BENEFICIARIO  := reg.NATUREZA_BENEFICIARIO;
          v_dados.CNATUTITU              := reg.CNATUTITU;
          v_dados.CMODAPLAN              := reg.CMODAPLAN;
          v_dados.VALOR                  := reg.VALOR;
          v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
          v_dados.DATA_FINAL             := reg.DATA_FINAL;
          v_dados.DATA_CREDITO           := reg.DATA_CREDITO;
          v_dados.ID_USUARIO             := reg.ID_USUARIO;
          v_dados.ID_TITULAR             := reg.ID_TITULAR;
          v_dados.NUTITUSUA              := reg.NUTITUSUA;
          v_dados.ID_ORIGINAL            := reg.ID_ORIGINAL;
          v_dados.DESCRICAO              := reg.DESCRICAO;
          v_dados.TIPO_DADO              := reg.TIPO_DADO;
          v_dados.COMPETENCIA_BASE_RN314 := reg.COMPETENCIA_BASE_RN314;
          v_dados.ID_GUIA                := reg.ID_GUIA;
          v_dados.ID_CONTA               := reg.ID_CONTA;
          v_dados.NNPARPACON             := reg.NNPARPACON;
          v_dados.DATA_CONTA             := reg.DATA_CONTA;
          v_dados.ID_PRESTADOR           := reg.ID_PRESTADOR;
          v_dados.NNUMEADPR              := reg.NNUMEADPR;
          v_dados.CTRECTXMEN             := reg.CTRECTXMEN;
          v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
          v_dados.BASE_ISS_FATURAMENTO   := reg.BASE_ISS_FATURAMENTO;
          v_dados.CCTB_CONGE             := reg.CCTB_CONGE;
          v_dados.CCTB_LOPG              := reg.CCTB_LOPG;
          v_dados.NNUMECONT              := reg.NNUMECONT;
          v_dados.CFLAGPAGA              := reg.CFLAGPAGA;
          v_dados.CPAGOPAGA              := reg.CPAGOPAGA;
          v_dados.CCOMPPAGA              := reg.CCOMPPAGA;
            v_dados.CSITUTITU              := reg.CSITUTITU;
          v_dados.CANS_PLAN              := reg.CANS_PLAN;
          v_dados.CCINTPAGA              := reg.CCINTPAGA;
          v_dados.CTIPODUSPG             := reg.CTIPODUSPG;
          v_dados.DCANCPAGA              := reg.DCANCPAGA;
          v_dados.DINATPAGA              := reg.DINATPAGA;
          v_dados.DPARCPAGA              := reg.DPARCPAGA;
          v_dados.DGERAPAGA              := reg.DGERAPAGA;
          v_dados.DPAGAPAGA              := reg.DPAGAPAGA;
          v_dados.DVENCPAGA              := reg.DVENCPAGA;
          v_dados.DCONTTITU              := reg.DCONTTITU;
          v_dados.DCREDPAGA              := reg.DCREDPAGA;
            v_dados.DSITUTITU              := reg.DSITUTITU;
            v_dados.COMPETENCIA_BASE       := reg.COMPETENCIA_BASE;
          v_dados.DINICPAGA              := reg.DINICPAGA;
          v_dados.DFINAPAGA              := reg.DFINAPAGA;
          v_dados.DVIGETITU              := reg.DVIGETITU;
          v_dados.NNUMESETOR             := reg.NNUMESETOR;
          v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
          v_dados.NNUMELOPG              := reg.NNUMELOPG;
          v_dados.NNUMECONGE             := reg.NNUMECONGE;
            v_dados.NNUMEESTAB             := reg.NNUMEESTAB;
          v_dados.NENVILOPG              := reg.NENVILOPG;
          v_dados.NNUMEUSUA              := reg.NNUMEUSUA;
          v_dados.NNUMEEMPR              := reg.NNUMEEMPR;
          v_dados.NVENCPAGA              := reg.NVENCPAGA;
          v_dados.NVMENPAGA              := reg.NVMENPAGA;
          v_dados.CANS_TITU              := reg.CANS_TITU;
            pipe row (v_dados);
          end if;
        end loop;

        --Desconto Embutido no Parcelamento
        for reg in (select hsspaga.nnumepaga, hsspaga.dcredpaga data_credito,        hsspaga.nvencpaga, hsspaga.nvmenpaga,
                           hsspaga.cflagpaga,  hsspaga.cpagopaga, hsspaga.ccomppaga, hsspaga.dcancpaga, hsspaga.dinatpaga, hsspaga.dparcpaga,
                           hsspaga.dpagapaga,  hsspaga.dvencpaga, hsspaga.ndocupaga, hsspaga.dgerapaga, hsspaga.ccintpaga, hsspaga.nutitusua,
                           hsspaga.dcredpaga,  hsspaga.dinicpaga, hsspaga.dfinapaga, hsspaga.nnumeusua, hsspaga.nnumesetor, hsspaga.nenvilopg,
                           hsspaga.nnumeusua id_usuario,
                           hsspaga.nnumeusua id_titular,
                           hssplan.nnumeplan, hssplan.clei_plan, hssplan.ccobeplan, hssplan.ccodiplan,
                           hssplan.cdescplan, hssplan.cmodaplan, hssplan.cans_plan,
                           nvl(-hsspaga.ndesepaga,0) valor,to_char(null) ctipoduspg,
                           decode(p_cceconf,'8',hsspaga.dinicpaga,'9',trunc(hsspaga.dgerapaga),trunc(hsspaga.dgerapaga)) data_inicial,
                           decode(p_cceconf,'8',hsspaga.dinicpaga,'9',trunc(hsspaga.dgerapaga),trunc(hsspaga.dgerapaga)) data_final,
                           0 id_original,
                           hsstitu.csitutitu,  hsstitu.dconttitu,  hsstitu.nnumetitu, hsstitu.dsitutitu,
                           hsstitu.nnumeconge, hsspaga.nnumeestab, hsstitu.nnumeempr, hsstitu.dvigetitu, hsstitu.cans_titu,
                           decode(nvl(hsstitu.cbenetitu,'1'),'1','B','2','B','3','C','5','5','6','F') cbenetitu, hsstitu.cbenetitu natureza_beneficiario, hsstitu.cnatutitu,
                           case when v_cconceitoplanocont = 'C' then
                                  decode(hsstitu.nnumeempr,null,'PF',decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                                when v_cconceitoplanocont = 'P' then
                                  decode(hsstitu.nnumeempr,null,decode(cnatutitu,'3','PJ','4','PJ','PF'),decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                           end tipo_pessoa,
                           nvl(hssconge.cctb_conge,'S') cctb_conge,
                           hsslopg.nnumelopg, hsslopg.cctb_lopg,hsslopg.nnumecont,
                           decode(p_cceconf,'8',nvl(hsspaga.dinicpaga,hsspaga.dgerapaga),'9',hsspaga.dgerapaga,'10',hsspaga.dgerapaga) competencia_base,
                           decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),'7',trunc(hsspaga.dgerapaga),'9',trunc(hsspaga.dgerapaga),'10',trunc(hsspaga.dgerapaga),hsspaga.dinicpaga) competencia_base_rn314,
                           13 sequencia,-2 id, 'S' contabiliza, ' ' despesa, ' ' rede, ' ' tipo_despesa,
                           'Desconto embutido' descricao,'DESCONTO' tipo_dado,
                           to_number(null) id_guia, to_number(null) id_conta, to_number(null) nnparpacon, to_date(null) data_conta, to_number(null) id_prestador,
                           to_number(null) nnumeadpr, 'A' ctrectxmen, 'S' base_iss_faturamento
                      from hsspaga, hsstitu, hssplan, hssconge, hsslopg
                     where hsspaga.nnumepaga   = mensalidades.nnumepaga
                       and hsspaga.nnumelopg   = hsslopg.nnumelopg
                       and hsslopg.cctb_lopg   = 'S'
                       and hsspaga.nnumetitu   = hsstitu.nnumetitu
                       and hsstitu.nnumeconge  = hssconge.nnumeconge(+)
                       and hsstitu.nnumeplan   = hssplan.nnumeplan
                       and ndesepaga <> 0) loop

          if reg.cctb_conge = 'S' then
            v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
            v_dados.SEQUENCIA              := reg.SEQUENCIA;
            v_dados.ID                     := reg.ID;
            v_dados.CONTABILIZA            := reg.CONTABILIZA;
            v_dados.DESPESA                := reg.DESPESA;
            v_dados.REDE                   := reg.REDE;
            v_dados.TIPO_DESPESA           := reg.TIPO_DESPESA;
            v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
            v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
            v_dados.CCODIPLAN              := reg.CCODIPLAN;
            v_dados.CDESCPLAN              := reg.CDESCPLAN;
            v_dados.NNUMETITU              := reg.NNUMETITU;
            v_dados.TIPO_PESSOA            := reg.TIPO_PESSOA;
            v_dados.CBENETITU              := reg.CBENETITU;
            v_dados.NATUREZA_BENEFICIARIO  := reg.NATUREZA_BENEFICIARIO;
            v_dados.CNATUTITU              := reg.CNATUTITU;
            v_dados.CMODAPLAN              := reg.CMODAPLAN;
            v_dados.VALOR                  := reg.VALOR;
            v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
            v_dados.DATA_FINAL             := reg.DATA_FINAL;
            v_dados.DATA_CREDITO           := reg.DATA_CREDITO;
            v_dados.ID_USUARIO             := reg.ID_USUARIO;
            v_dados.ID_TITULAR             := reg.ID_TITULAR;
            v_dados.NUTITUSUA              := reg.NUTITUSUA;
            v_dados.ID_ORIGINAL            := reg.ID_ORIGINAL;
            v_dados.DESCRICAO              := reg.DESCRICAO;
            v_dados.TIPO_DADO              := reg.TIPO_DADO;
            v_dados.COMPETENCIA_BASE_RN314 := reg.COMPETENCIA_BASE_RN314;
            v_dados.ID_GUIA                := reg.ID_GUIA;
            v_dados.ID_CONTA               := reg.ID_CONTA;
            v_dados.NNPARPACON             := reg.NNPARPACON;
            v_dados.DATA_CONTA             := reg.DATA_CONTA;
            v_dados.ID_PRESTADOR           := reg.ID_PRESTADOR;
            v_dados.NNUMEADPR              := reg.NNUMEADPR;
            v_dados.CTRECTXMEN             := reg.CTRECTXMEN;
            v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
            v_dados.BASE_ISS_FATURAMENTO   := reg.BASE_ISS_FATURAMENTO;
            v_dados.CCTB_CONGE             := reg.CCTB_CONGE;
            v_dados.CCTB_LOPG              := reg.CCTB_LOPG;
            v_dados.NNUMECONT              := reg.NNUMECONT;
            v_dados.CFLAGPAGA              := reg.CFLAGPAGA;
            v_dados.CPAGOPAGA              := reg.CPAGOPAGA;
            v_dados.CCOMPPAGA              := reg.CCOMPPAGA;
            v_dados.CSITUTITU              := reg.CSITUTITU;
            v_dados.CANS_PLAN              := reg.CANS_PLAN;
            v_dados.CCINTPAGA              := reg.CCINTPAGA;
            v_dados.CTIPODUSPG             := reg.CTIPODUSPG;
            v_dados.DCANCPAGA              := reg.DCANCPAGA;
            v_dados.DINATPAGA              := reg.DINATPAGA;
            v_dados.DPARCPAGA              := reg.DPARCPAGA;
            v_dados.DGERAPAGA              := reg.DGERAPAGA;
            v_dados.DPAGAPAGA              := reg.DPAGAPAGA;
            v_dados.DVENCPAGA              := reg.DVENCPAGA;
            v_dados.DCONTTITU              := reg.DCONTTITU;
            v_dados.DCREDPAGA              := reg.DCREDPAGA;
            v_dados.DSITUTITU              := reg.DSITUTITU;
            v_dados.COMPETENCIA_BASE       := reg.COMPETENCIA_BASE;
            v_dados.DINICPAGA              := reg.DINICPAGA;
            v_dados.DFINAPAGA              := reg.DFINAPAGA;
            v_dados.DVIGETITU              := reg.DVIGETITU;
            v_dados.NNUMESETOR             := reg.NNUMESETOR;
            v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
            v_dados.NNUMELOPG              := reg.NNUMELOPG;
            v_dados.NNUMECONGE             := reg.NNUMECONGE;
            v_dados.NNUMEESTAB             := reg.NNUMEESTAB;
            v_dados.NENVILOPG              := reg.NENVILOPG;
            v_dados.NNUMEUSUA              := reg.NNUMEUSUA;
            v_dados.NNUMEEMPR              := reg.NNUMEEMPR;
            v_dados.NVENCPAGA              := reg.NVENCPAGA;
            v_dados.NVMENPAGA              := reg.NVMENPAGA;
            v_dados.CANS_TITU              := reg.CANS_TITU;
          pipe row (v_dados);
        end if;
      end loop;

        --Parcelamento
        for reg in (select hsspaga.nnumepaga, hsspaga.dcredpaga data_credito,        hsspaga.nvencpaga, hsspaga.nvmenpaga,
                           hsspaga.cflagpaga,  hsspaga.cpagopaga, hsspaga.ccomppaga, hsspaga.dcancpaga, hsspaga.dinatpaga, hsspaga.dparcpaga,
                           hsspaga.dpagapaga,  hsspaga.dvencpaga, hsspaga.ndocupaga, hsspaga.dgerapaga, hsspaga.ccintpaga, hsspaga.nutitusua,
                           hsspaga.dcredpaga,  hsspaga.dinicpaga, hsspaga.dfinapaga, hsspaga.nnumeusua, hsspaga.nnumesetor, hsspaga.nenvilopg,
                           hsspaga.nnumeusua id_usuario,
                           hsspaga.nnumeusua id_titular,
                           hssplan.nnumeplan, hssplan.clei_plan, hssplan.ccobeplan, hssplan.ccodiplan,
                           hssplan.cdescplan, hssplan.cmodaplan, hssplan.cans_plan,
                           hssdparc.nvalodparc valor,to_char(null) ctipoduspg,
                           decode(p_cceconf,'8',hsspaga.dinicpaga,'9',trunc(hsspaga.dgerapaga),trunc(hsspaga.dgerapaga)) data_inicial,
                           decode(p_cceconf,'8',hsspaga.dinicpaga,'9',trunc(hsspaga.dgerapaga),trunc(hsspaga.dgerapaga)) data_final,
                           hssdparc.norippaga id_original,
                           hsstitu.csitutitu,  hsstitu.dconttitu,  hsstitu.nnumetitu, hsstitu.dsitutitu,
                           hsstitu.nnumeconge, hsspaga.nnumeestab, hsstitu.nnumeempr, hsstitu.dvigetitu, hsstitu.cans_titu,
                           decode(nvl(hsstitu.cbenetitu,'1'),'1','B','2','B','3','C','5','5','6','F') cbenetitu, hsstitu.cbenetitu natureza_beneficiario, hsstitu.cnatutitu,
                           case when v_cconceitoplanocont = 'C' then
                                  decode(hsstitu.nnumeempr,null,'PF',decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                                when v_cconceitoplanocont = 'P' then
                                  decode(hsstitu.nnumeempr,null,decode(cnatutitu,'3','PJ','4','PJ','PF'),decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                           end tipo_pessoa,
                           nvl(hssconge.cctb_conge,'S') cctb_conge,
                           hsslopg.nnumelopg, hsslopg.cctb_lopg,hsslopg.nnumecont,
                           decode(p_cceconf,'8',nvl(hsspaga.dinicpaga,hsspaga.dgerapaga),'9',hsspaga.dgerapaga,'10',hsspaga.dgerapaga) competencia_base,
                           decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),'7',trunc(hsspaga.dgerapaga),'9',trunc(hsspaga.dgerapaga),'10',trunc(hsspaga.dgerapaga),hsspaga.dinicpaga) competencia_base_rn314,
                           13 sequencia,decode(hssdparc.cdescdparc,'Imposto embutido',-3,'Desconto embutido',-2,-1) id, 'N' contabiliza, ' ' despesa, ' ' rede, ' ' tipo_despesa,
                           hssdparc.cdescdparc descricao,'DPARC' tipo_dado,
                           to_number(null) id_guia, to_number(null) id_conta, to_number(null) nnparpacon, to_date(null) data_conta, to_number(null) id_prestador,
                           to_number(null) nnumeadpr, 'A' ctrectxmen, 'S' base_iss_faturamento
                      from hsspaga, hsstitu, hssplan, hssdparc, hssconge, hsslopg
                     where hsspaga.nnumepaga   = mensalidades.nnumepaga
                        and hsspaga.nnumelopg = hsslopg.nnumelopg
                        and hsslopg.cctb_lopg   = 'S'
                        and hsstitu.nnumeconge = hssconge.nnumeconge(+)
                       and hsspaga.nnumetitu   = hsstitu.nnumetitu
                       and hsstitu.nnumeplan   = hssplan.nnumeplan
                       and hsspaga.nnumepaga   = hssdparc.nnumepaga) loop

        if reg.cctb_conge = 'S' then
          v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
          v_dados.SEQUENCIA              := reg.SEQUENCIA;
          v_dados.ID                     := reg.ID;
          v_dados.CONTABILIZA            := reg.CONTABILIZA;
          v_dados.DESPESA                := reg.DESPESA;
          v_dados.REDE                   := reg.REDE;
          v_dados.TIPO_DESPESA           := reg.TIPO_DESPESA;
          v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
          v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
          v_dados.CCODIPLAN              := reg.CCODIPLAN;
          v_dados.CDESCPLAN              := reg.CDESCPLAN;
          v_dados.NNUMETITU              := reg.NNUMETITU;
          v_dados.TIPO_PESSOA            := reg.TIPO_PESSOA;
          v_dados.CBENETITU              := reg.CBENETITU;
            v_dados.NATUREZA_BENEFICIARIO  := reg.NATUREZA_BENEFICIARIO;
          v_dados.CNATUTITU              := reg.CNATUTITU;
          v_dados.CMODAPLAN              := reg.CMODAPLAN;
          v_dados.VALOR                  := reg.VALOR;
          v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
          v_dados.DATA_FINAL             := reg.DATA_FINAL;
          v_dados.DATA_CREDITO           := reg.DATA_CREDITO;
          v_dados.ID_USUARIO             := reg.ID_USUARIO;
          v_dados.ID_TITULAR             := reg.ID_TITULAR;
          v_dados.NUTITUSUA              := reg.NUTITUSUA;
          v_dados.ID_ORIGINAL            := reg.ID_ORIGINAL;
          v_dados.DESCRICAO              := reg.DESCRICAO;
          v_dados.TIPO_DADO              := reg.TIPO_DADO;
          v_dados.COMPETENCIA_BASE_RN314 := reg.COMPETENCIA_BASE_RN314;
          v_dados.ID_GUIA                := reg.ID_GUIA;
          v_dados.ID_CONTA               := reg.ID_CONTA;
          v_dados.NNPARPACON             := reg.NNPARPACON;
          v_dados.DATA_CONTA             := reg.DATA_CONTA;
          v_dados.ID_PRESTADOR           := reg.ID_PRESTADOR;
          v_dados.NNUMEADPR              := reg.NNUMEADPR;
          v_dados.CTRECTXMEN             := reg.CTRECTXMEN;
          v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
          v_dados.BASE_ISS_FATURAMENTO   := reg.BASE_ISS_FATURAMENTO;
          v_dados.CCTB_CONGE             := reg.CCTB_CONGE;
          v_dados.CCTB_LOPG              := reg.CCTB_LOPG;
          v_dados.NNUMECONT              := reg.NNUMECONT;
          v_dados.CFLAGPAGA              := reg.CFLAGPAGA;
          v_dados.CPAGOPAGA              := reg.CPAGOPAGA;
          v_dados.CCOMPPAGA              := reg.CCOMPPAGA;
            v_dados.CSITUTITU              := reg.CSITUTITU;
          v_dados.CANS_PLAN              := reg.CANS_PLAN;
          v_dados.CCINTPAGA              := reg.CCINTPAGA;
          v_dados.CTIPODUSPG             := reg.CTIPODUSPG;
          v_dados.DCANCPAGA              := reg.DCANCPAGA;
          v_dados.DINATPAGA              := reg.DINATPAGA;
          v_dados.DPARCPAGA              := reg.DPARCPAGA;
          v_dados.DGERAPAGA              := reg.DGERAPAGA;
          v_dados.DPAGAPAGA              := reg.DPAGAPAGA;
          v_dados.DVENCPAGA              := reg.DVENCPAGA;
          v_dados.DCONTTITU              := reg.DCONTTITU;
          v_dados.DCREDPAGA              := reg.DCREDPAGA;
            v_dados.DSITUTITU              := reg.DSITUTITU;
            v_dados.COMPETENCIA_BASE       := reg.COMPETENCIA_BASE;
          v_dados.DINICPAGA              := reg.DINICPAGA;
          v_dados.DFINAPAGA              := reg.DFINAPAGA;
          v_dados.DVIGETITU              := reg.DVIGETITU;
          v_dados.NNUMESETOR             := reg.NNUMESETOR;
          v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
          v_dados.NNUMELOPG              := reg.NNUMELOPG;
          v_dados.NNUMECONGE             := reg.NNUMECONGE;
            v_dados.NNUMEESTAB             := reg.NNUMEESTAB;
          v_dados.NENVILOPG              := reg.NENVILOPG;
          v_dados.NNUMEUSUA              := reg.NNUMEUSUA;
          v_dados.NNUMEEMPR              := reg.NNUMEEMPR;
          v_dados.NVENCPAGA              := reg.NVENCPAGA;
          v_dados.NVMENPAGA              := reg.NVMENPAGA;
          v_dados.CANS_TITU              := reg.CANS_TITU;
            pipe row (v_dados);
          end if;
        end loop;
      end if;
    end loop;
  end Fun_Comp_Outras_Receitas;

  function Fun_Comp_Aditivo(p_DataInicio in Date , p_DataFim in Date, p_cceconf in varchar2, p_TipoPag in varchar2 default null, p_IdPaga in number default null, p_Quadro in varchar2 default null) return typ_tb_ctb_ce_composicao pipelined as
  v_dados              typ_ctb_ce_composicao;
  v_cconceitoplanocont varchar2(1);
  begin
    v_cconceitoplanocont  := nvl(parametro_string('CCONCEITO_PLANO_CONT'),'C');
    for mensalidades in (select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro is null
                           and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                           and exists (select hssdadpg.nnumepaga
                                         from hssadtpg,hssdadpg,hsstxmen
                                        where hssadtpg.nnumepaga = hsspaga.nnumepaga
                                          and hssadtpg.nnumetxmen = hsstxmen.nnumetxmen
                                          and hssadtpg.nnumepaga  = hssdadpg.nnumepaga
                                          and hssadtpg.nnumeusua  = hssdadpg.nnumeusua
                                          and hssadtpg.nnumetxmen = hssdadpg.nnumetxmen
                                          and cprtdtxmen = '1'
                                          and dinicdadpg >= p_DataInicio
                                          and dinicdadpg < p_DataFim + 1
                                          and ctipodadpg not in ('P','R')
                                       union all
                                       select hssdadpg.nnumepaga
                                         from hssadtpg,hssdadpg,hsstxmen
                                        where hssadtpg.nnumepaga = hsspaga.nnumepaga
                                          and hssadtpg.nnumetxmen = hsstxmen.nnumetxmen
                                          and hssadtpg.nnumepaga  = hssdadpg.nnumepaga
                                          and hssadtpg.nnumeusua  = hssdadpg.nnumeusua
                                          and hssadtpg.nnumetxmen = hssdadpg.nnumetxmen
                                          and cprtdtxmen = '1'
                                          and hsspaga.dinicpaga >= p_DataInicio
                                          and hsspaga.dinicpaga < p_DataFim + 1
                                          and ctipodadpg in ('P','R')
                                       union all
                                       select hssdadpg.nnumepaga
                                         from hssadtpg,hssdadpg,hsstxmen
                                        where hssadtpg.nnumepaga = hsspaga.nnumepaga
                                          and hssadtpg.nnumetxmen = hsstxmen.nnumetxmen
                                          and hssadtpg.nnumepaga  = hssdadpg.nnumepaga
                                          and hssadtpg.nnumeusua  = hssdadpg.nnumeusua
                                          and hssadtpg.nnumetxmen = hssdadpg.nnumetxmen
                                          and cprtdtxmen in ('2','N')
                                          and hsspaga.dgerapaga >= p_DataInicio
                                          and hsspaga.dgerapaga < p_DataFim + 1
                                       union all
                                       select hssdadpg.nnumepaga
                                         from hssadtpg,hssdadpg,hsstxmen
                                        where hssadtpg.nnumepaga = hsspaga.nnumepaga
                                          and hssadtpg.nnumetxmen = hsstxmen.nnumetxmen
                                          and hssadtpg.nnumepaga  = hssdadpg.nnumepaga
                                          and hssadtpg.nnumeusua  = hssdadpg.nnumeusua
                                          and hssadtpg.nnumetxmen = hssdadpg.nnumetxmen
                                          and cprtdtxmen = '3'
                                          and hsspaga.dvencpaga >= p_DataInicio
                                          and hsspaga.dvencpaga < p_DataFim + 1
                                       union all
                                       select hssdadpg.nnumepaga
                                         from hssadtpg,hssdadpg,hsstxmen
                                        where hssadtpg.nnumepaga = hsspaga.nnumepaga
                                          and hssadtpg.nnumetxmen = hsstxmen.nnumetxmen
                                          and hssadtpg.nnumepaga  = hssdadpg.nnumepaga
                                          and hssadtpg.nnumeusua  = hssdadpg.nnumeusua
                                          and hssadtpg.nnumetxmen = hssdadpg.nnumetxmen
                                          and cprtdtxmen = '4'
                                          and hsspaga.dinicpaga >= p_DataInicio
                                          and hsspaga.dinicpaga < p_DataFim + 1)
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '0'
                           and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                           and ((hsspaga.cpagopaga = 'N') or (hsspaga.cpagopaga = 'S' and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) > p_DataFim))
                           and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                           and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                           and ((hsspaga.dparcpaga is null) or (hsspaga.dparcpaga > p_DataFim))
                           and ((hsspaga.cflagpaga <> 'P') or ((hsspaga.cflagpaga = 'P') and (hsspaga.dgerapaga < p_DataFim + 1)))
                           and exists (select hssdadpg.nnumepaga
                                          from hssadtpg,hssdadpg,hsstxmen
                                         where hssadtpg.nnumepaga = hsspaga.nnumepaga
                                           and hssadtpg.nnumetxmen = hsstxmen.nnumetxmen
                                           and hssadtpg.nnumepaga  = hssdadpg.nnumepaga
                                           and hssadtpg.nnumeusua  = hssdadpg.nnumeusua
                                           and hssadtpg.nnumetxmen = hssdadpg.nnumetxmen
                                           and cprtdtxmen = '1'
                                           and dinicdadpg >= p_DataInicio
                                           and dinicdadpg < p_DataFim + 1
                                           and ctipodadpg not in ('P', 'R')
                                        union all
                                        select hssdadpg.nnumepaga
                                          from hssadtpg,hssdadpg,hsstxmen
                                         where hssadtpg.nnumepaga = hsspaga.nnumepaga
                                           and hssadtpg.nnumetxmen = hsstxmen.nnumetxmen
                                           and hssadtpg.nnumepaga  = hssdadpg.nnumepaga
                                           and hssadtpg.nnumeusua  = hssdadpg.nnumeusua
                                           and hssadtpg.nnumetxmen = hssdadpg.nnumetxmen
                                           and cprtdtxmen = '1'
                                           and hsspaga.dinicpaga >= p_DataInicio
                                           and hsspaga.dinicpaga < p_DataFim + 1
                                           and ctipodadpg in ('P', 'R')
                                        union all
                                        select hssdadpg.nnumepaga
                                          from hssadtpg,hssdadpg,hsstxmen
                                         where hssadtpg.nnumepaga = hsspaga.nnumepaga
                                           and hssadtpg.nnumetxmen = hsstxmen.nnumetxmen
                                           and hssadtpg.nnumepaga  = hssdadpg.nnumepaga
                                           and hssadtpg.nnumeusua  = hssdadpg.nnumeusua
                                           and hssadtpg.nnumetxmen = hssdadpg.nnumetxmen
                                           and cprtdtxmen in ('2','N')
                                           and hsspaga.dgerapaga >= p_DataInicio
                                           and hsspaga.dgerapaga < p_DataFim + 1
                                        union all
                                        select hssdadpg.nnumepaga
                                          from hssadtpg,hssdadpg,hsstxmen
                                         where hssadtpg.nnumepaga = hsspaga.nnumepaga
                                           and hssadtpg.nnumetxmen = hsstxmen.nnumetxmen
                                           and hssadtpg.nnumepaga  = hssdadpg.nnumepaga
                                           and hssadtpg.nnumeusua  = hssdadpg.nnumeusua
                                           and hssadtpg.nnumetxmen = hssdadpg.nnumetxmen
                                           and cprtdtxmen = '3'
                                           and hsspaga.dvencpaga >= p_DataInicio
                                           and hsspaga.dvencpaga < p_DataFim + 1
                                        union all
                                          select hssdadpg.nnumepaga
                                            from hssadtpg,hssdadpg,hsstxmen
                                           where hssadtpg.nnumepaga = hsspaga.nnumepaga
                                             and hssadtpg.nnumetxmen = hsstxmen.nnumetxmen
                                             and hssadtpg.nnumepaga  = hssdadpg.nnumepaga
                                             and hssadtpg.nnumeusua  = hssdadpg.nnumeusua
                                             and hssadtpg.nnumetxmen = hssdadpg.nnumetxmen
                                             and cprtdtxmen = '4'
                                             and hsspaga.dinicpaga >= p_DataInicio
                                             and hsspaga.dinicpaga < p_DataFim + 1)
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '2'
                           and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                           and (hsspaga.cpagopaga = 'S' and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim +1)
                           and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                           and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                           and ((hsspaga.dparcpaga is null) or (hsspaga.dparcpaga > p_DataFim))
                           and ((hsspaga.cflagpaga <> 'P') or ((hsspaga.cflagpaga = 'P') and (hsspaga.dgerapaga < p_DataFim + 1)))
                           and exists (select hssdadpg.nnumepaga
                                          from hssadtpg,hssdadpg,hsstxmen
                                         where hssadtpg.nnumepaga = hsspaga.nnumepaga
                                           and hssadtpg.nnumetxmen = hsstxmen.nnumetxmen
                                           and hssadtpg.nnumepaga  = hssdadpg.nnumepaga
                                           and hssadtpg.nnumeusua  = hssdadpg.nnumeusua
                                           and hssadtpg.nnumetxmen = hssdadpg.nnumetxmen
                                           and cprtdtxmen = '1'
                                           and hsspaga.dinicpaga > p_DataFim
                                        union all
                                        select hssdadpg.nnumepaga
                                          from hssadtpg,hssdadpg,hsstxmen
                                         where hssadtpg.nnumepaga = hsspaga.nnumepaga
                                           and hssadtpg.nnumetxmen = hsstxmen.nnumetxmen
                                           and hssadtpg.nnumepaga  = hssdadpg.nnumepaga
                                           and hssadtpg.nnumeusua  = hssdadpg.nnumeusua
                                           and hssadtpg.nnumetxmen = hssdadpg.nnumetxmen
                                           and cprtdtxmen in ('2','N')
                                           and hsspaga.dgerapaga > p_DataFim
                                        union all
                                        select hssdadpg.nnumepaga
                                          from hssadtpg,hssdadpg,hsstxmen
                                         where hssadtpg.nnumepaga = hsspaga.nnumepaga
                                           and hssadtpg.nnumetxmen = hsstxmen.nnumetxmen
                                           and hssadtpg.nnumepaga  = hssdadpg.nnumepaga
                                           and hssadtpg.nnumeusua  = hssdadpg.nnumeusua
                                           and hssadtpg.nnumetxmen = hssdadpg.nnumetxmen
                                           and cprtdtxmen = '3'
                                           and hsspaga.dvencpaga > p_DataFim
                                        union all
                                        select hssdadpg.nnumepaga
                                          from hssadtpg,hssdadpg,hsstxmen
                                         where hssadtpg.nnumepaga = hsspaga.nnumepaga
                                           and hssadtpg.nnumetxmen = hsstxmen.nnumetxmen
                                           and hssadtpg.nnumepaga  = hssdadpg.nnumepaga
                                           and hssadtpg.nnumeusua  = hssdadpg.nnumeusua
                                           and hssadtpg.nnumetxmen = hssdadpg.nnumetxmen
                                           and cprtdtxmen = '4'
                                           and hsspaga.dinicpaga > p_DataFim)
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '3'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadtpg.nnumepaga
                                          from hssadtpg,hssdadpg,hsstxmen
                                         where hssadtpg.nnumepaga = hsspaga.nnumepaga
                                           and hssadtpg.nnumetxmen = hsstxmen.nnumetxmen
                                           and hssdadpg.nnumepaga = hssadtpg.nnumepaga
                                           and hssdadpg.nnumeusua = hssadtpg.nnumeusua
                                           and hssdadpg.nnumetxmen = hssadtpg.nnumetxmen
                                           and cprtdtxmen = '1'
                                           and dinicdadpg < p_DataFim + 1
                                           and ((hsspaga.cpagopaga = 'N') or
                                                (hsspaga.cpagopaga = 'S' and (decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) > p_DataFim or
                                                                              decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim + 1 and dinicdadpg > p_DataFim)))
                                           and ctipodadpg not in ('P','R')
                                        union all
                                        select hssadtpg.nnumepaga
                                          from hssadtpg,hssdadpg,hsstxmen
                                         where hssadtpg.nnumepaga = hsspaga.nnumepaga
                                           and hssadtpg.nnumetxmen = hsstxmen.nnumetxmen
                                           and hssdadpg.nnumepaga = hssadtpg.nnumepaga
                                           and hssdadpg.nnumeusua = hssadtpg.nnumeusua
                                           and hssdadpg.nnumetxmen = hssadtpg.nnumetxmen
                                           and cprtdtxmen = '1'
                                           and hsspaga.dinicpaga < p_DataFim + 1
                                           and ((hsspaga.cpagopaga = 'N') or
                                                (hsspaga.cpagopaga = 'S' and (decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) > p_DataFim or
                                                                              decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim + 1 and hsspaga.dinicpaga > p_DataFim)))
                                           and ctipodadpg in ('P','R')
                                        union all
                                        select hssadtpg.nnumepaga
                                          from hssadtpg,hssdadpg,hsstxmen
                                         where hssadtpg.nnumepaga = hsspaga.nnumepaga
                                           and hssadtpg.nnumetxmen = hsstxmen.nnumetxmen
                                           and hssdadpg.nnumepaga = hssadtpg.nnumepaga
                                           and hssdadpg.nnumeusua = hssadtpg.nnumeusua
                                           and hssdadpg.nnumetxmen = hssadtpg.nnumetxmen
                                           and cprtdtxmen in ('2','N')
                                           and trunc(hsspaga.dgerapaga) < p_DataFim + 1
                                           and ((hsspaga.cpagopaga = 'N') or
                                                (hsspaga.cpagopaga = 'S' and (decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) > p_DataFim or
                                                                              decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim + 1 and trunc(hsspaga.dgerapaga) > p_DataFim)))
                                         union all
                                         select hssadtpg.nnumepaga
                                          from hssadtpg,hssdadpg,hsstxmen
                                         where hssadtpg.nnumepaga = hsspaga.nnumepaga
                                           and hssadtpg.nnumetxmen = hsstxmen.nnumetxmen
                                           and hssdadpg.nnumepaga = hssadtpg.nnumepaga
                                           and hssdadpg.nnumeusua = hssadtpg.nnumeusua
                                           and hssdadpg.nnumetxmen = hssadtpg.nnumetxmen
                                           and cprtdtxmen = '3'
                                           and hsspaga.dvencpaga < p_DataFim + 1
                                           and ((hsspaga.cpagopaga = 'N') or
                                                (hsspaga.cpagopaga = 'S' and (decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) > p_DataFim or
                                                                              decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim + 1 and hsspaga.dvencpaga > p_DataFim)))
                                         union all
                                         select hssadtpg.nnumepaga
                                          from hssadtpg,hssdadpg,hsstxmen
                                         where hssadtpg.nnumepaga = hsspaga.nnumepaga
                                           and hssadtpg.nnumetxmen = hsstxmen.nnumetxmen
                                           and hssdadpg.nnumepaga = hssadtpg.nnumepaga
                                           and hssdadpg.nnumeusua = hssadtpg.nnumeusua
                                           and hssdadpg.nnumetxmen = hssadtpg.nnumetxmen
                                           and cprtdtxmen = '4'
                                           and hsspaga.dinicpaga < p_DataFim + 1
                                           and ((hsspaga.cpagopaga = 'N') or
                                                (hsspaga.cpagopaga = 'S' and (decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) > p_DataFim or
                                                                              decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim + 1 and hsspaga.dinicpaga > p_DataFim))))
                            and decode(p_cceconf,'8',nvl(dinicpaga,dgerapaga),'9',dgerapaga,'10',dgerapaga) < p_DataFim + 1
                            and hsspaga.dgerapaga < p_DataFim + 1
                            and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                            and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                            and ((hsspaga.dparcpaga is null) or (hsspaga.dparcpaga > p_DataFim))
                            and ((hsspaga.cflagpaga <> 'P') or
                                 ((hsspaga.cflagpaga = 'P') and (hsspaga.dgerapaga < p_DataFim + 1) ))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '4'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) >= p_DataInicio
                            and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim + 1
                            and exists (select hssdadpg.nnumepaga from hssadtpg,hssdadpg,hsstxmen
                                         where hssadtpg.nnumepaga = hsspaga.nnumepaga
                                           and hssadtpg.nnumetxmen = hsstxmen.nnumetxmen
                                           and hssdadpg.nnumepaga = hssadtpg.nnumepaga
                                           and hssdadpg.nnumeusua = hssadtpg.nnumeusua
                                           and hssdadpg.nnumetxmen = hssadtpg.nnumetxmen)
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where (p_Quadro = '6' or p_Quadro = '10')
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssdadpg.nnumepaga
                                          from hssadtpg,hssdadpg,hsstxmen
                                         where hssadtpg.nnumepaga = hsspaga.nnumepaga
                                           and hssadtpg.nnumetxmen = hsstxmen.nnumetxmen
                                           and hssadtpg.nnumepaga  = hssdadpg.nnumepaga
                                           and hssadtpg.nnumeusua  = hssdadpg.nnumeusua
                                           and hssadtpg.nnumetxmen = hssdadpg.nnumetxmen
                                           and cprtdtxmen = '1'
                                           and dinicdadpg >= p_DataInicio
                                           and dinicdadpg < p_DataFim + 1
                                           and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga >= dinicdadpg))
                                           and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga >= dinicdadpg))
                                           and ctipodadpg not in ('P','R')
                                        union all
                                        select hssdadpg.nnumepaga
                                          from hssadtpg,hssdadpg,hsstxmen
                                         where hssadtpg.nnumepaga = hsspaga.nnumepaga
                                           and hssadtpg.nnumetxmen = hsstxmen.nnumetxmen
                                           and hssadtpg.nnumepaga  = hssdadpg.nnumepaga
                                           and hssadtpg.nnumeusua  = hssdadpg.nnumeusua
                                           and hssadtpg.nnumetxmen = hssdadpg.nnumetxmen
                                           and cprtdtxmen = '1'
                                           and hsspaga.dinicpaga >= p_DataInicio
                                           and hsspaga.dinicpaga < p_DataFim + 1
                                           and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga >= hsspaga.dinicpaga))
                                           and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga >= hsspaga.dinicpaga))
                                           and ctipodadpg in ('P','R')
                                        union all
                                        select hssdadpg.nnumepaga
                                          from hssadtpg,hssdadpg,hsstxmen
                                         where hssadtpg.nnumepaga = hsspaga.nnumepaga
                                           and hssadtpg.nnumetxmen = hsstxmen.nnumetxmen
                                           and hssadtpg.nnumepaga  = hssdadpg.nnumepaga
                                           and hssadtpg.nnumeusua  = hssdadpg.nnumeusua
                                           and hssadtpg.nnumetxmen = hssdadpg.nnumetxmen
                                           and cprtdtxmen in ('2','N')
                                           and hsspaga.dgerapaga >= p_DataInicio
                                           and hsspaga.dgerapaga < p_DataFim + 1
                                           and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga >= trunc(hsspaga.dgerapaga)))
                                           and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga >= trunc(hsspaga.dgerapaga)))
                                        union all
                                        select hssdadpg.nnumepaga
                                          from hssadtpg,hssdadpg,hsstxmen
                                         where hssadtpg.nnumepaga = hsspaga.nnumepaga
                                           and hssadtpg.nnumetxmen = hsstxmen.nnumetxmen
                                           and hssadtpg.nnumepaga  = hssdadpg.nnumepaga
                                           and hssadtpg.nnumeusua  = hssdadpg.nnumeusua
                                           and hssadtpg.nnumetxmen = hssdadpg.nnumetxmen
                                           and cprtdtxmen = '3'
                                           and hsspaga.dvencpaga >= p_DataInicio
                                           and hsspaga.dvencpaga < p_DataFim + 1
                                           and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga >= hsspaga.dvencpaga))
                                           and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga >= hsspaga.dvencpaga))
                                        union all
                                        select hssdadpg.nnumepaga
                                          from hssadtpg,hssdadpg,hsstxmen
                                         where hssadtpg.nnumepaga = hsspaga.nnumepaga
                                           and hssadtpg.nnumetxmen = hsstxmen.nnumetxmen
                                           and hssadtpg.nnumepaga  = hssdadpg.nnumepaga
                                           and hssadtpg.nnumeusua  = hssdadpg.nnumeusua
                                           and hssadtpg.nnumetxmen = hssdadpg.nnumetxmen
                                           and cprtdtxmen = '4'
                                           and hsspaga.dinicpaga >= p_DataInicio
                                           and hsspaga.dinicpaga < p_DataFim + 1
                                           and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga >= hsspaga.dinicpaga))
                                           and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga >= hsspaga.dinicpaga)))
                            and hsspaga.cflagpaga <> 'P'
                            and hsspaga.corigpaga <> 'D'
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '8'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and hsspaga.dcancpaga >= p_DataInicio
                            and hsspaga.dcancpaga < p_DataFim + 1
                            and exists (select hssdadpg.nnumepaga from hssadtpg,hssdadpg,hsstxmen
                                         where hssadtpg.nnumepaga = hsspaga.nnumepaga
                                           and hssadtpg.nnumetxmen = hsstxmen.nnumetxmen
                                           and hssdadpg.nnumepaga = hssadtpg.nnumepaga
                                           and hssdadpg.nnumeusua = hssadtpg.nnumeusua
                                           and hssdadpg.nnumetxmen = hssadtpg.nnumetxmen)
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '9'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and hsspaga.dinatpaga >= p_DataInicio
                            and hsspaga.dinatpaga < p_DataFim + 1
                            and exists (select hssdadpg.nnumepaga from hssadtpg,hssdadpg,hsstxmen
                                         where hssadtpg.nnumepaga = hsspaga.nnumepaga
                                           and hssadtpg.nnumetxmen = hsstxmen.nnumetxmen
                                           and hssdadpg.nnumepaga = hssadtpg.nnumepaga
                                           and hssdadpg.nnumeusua = hssadtpg.nnumeusua
                                           and hssdadpg.nnumetxmen = hssadtpg.nnumetxmen)) loop

      for reg in (select hsspaga.nnumepaga,  hsspaga.dcredpaga data_credito,       hsspaga.nvencpaga, hsspaga.nvmenpaga,
                         hsspaga.cflagpaga,  hsspaga.cpagopaga, hsspaga.ccomppaga, hsspaga.dcancpaga, hsspaga.dinatpaga, hsspaga.dparcpaga,
                         hsspaga.dpagapaga,  hsspaga.dvencpaga, hsspaga.ndocupaga, hsspaga.dgerapaga, hsspaga.ccintpaga, hsspaga.nutitusua,
                         hsspaga.dcredpaga,  hsspaga.dinicpaga, hsspaga.dfinapaga, hsspaga.nnumeusua, hsspaga.nnumesetor, hsspaga.nenvilopg,
                         hssadtpg.nnumeusua id_usuario,
                         hssusua.ntituusua id_titular,
                         hssplan.nnumeplan, hssplan.clei_plan, hssplan.ccobeplan, hssplan.ccodiplan,
                         hssplan.cdescplan, hssplan.cmodaplan, hssplan.cans_plan,
                         nvl(nvalodadpg,0) valor,to_char(null) ctipoduspg,
                         decode(nvl(cprtdtxmen,'1'),'1',decode(ctipodadpg,'P',dinicpaga,'R',dinicpaga,dinicdadpg),'2',trunc(hsspaga.dgerapaga),'3',hsspaga.dvencpaga, '4', hsspaga.dinicpaga, 'N', trunc(hsspaga.dgerapaga)) data_inicial,
                         decode(nvl(cprtdtxmen,'1'),'1',decode(ctipodadpg,'P',dfinapaga,'R',dfinapaga,decode(p_cceconf,'9',dfinadadpg,'10',dfinadadpg,dinicdadpg)),'2',trunc(hsspaga.dgerapaga),'3',hsspaga.dvencpaga,'4', hsspaga.dinicpaga, 'N', trunc(hsspaga.dgerapaga)) data_final,
                         nvl(hssdadpg.norippaga,hssadtpg.norippaga) id_original,
                         hsstitu.csitutitu,  hsstitu.dconttitu,  hsstitu.nnumetitu, hsstitu.dsitutitu,
                         hsstitu.nnumeconge, hsspaga.nnumeestab, hsstitu.nnumeempr, hsstitu.dvigetitu, hsstitu.cans_titu,
                         decode(nvl(hsstitu.cbenetitu,'1'),'1','B','2','B','3','C','5','5','6','F') cbenetitu, hsstitu.cbenetitu natureza_beneficiario, hsstitu.cnatutitu,
                         case when v_cconceitoplanocont = 'C' then
                                decode(hsstitu.nnumeempr,null,'PF',decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                              when v_cconceitoplanocont = 'P' then
                                decode(hsstitu.nnumeempr,null,decode(cnatutitu,'3','PJ','4','PJ','PF'),decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                         end tipo_pessoa,
                         nvl(hssconge.cctb_conge,'S') cctb_conge,
                         hsslopg.nnumelopg, hsslopg.cctb_lopg,hsslopg.nnumecont,
                         decode(p_cceconf,'8',nvl(dinicpaga,dgerapaga),'9',dgerapaga,'10',dgerapaga) competencia_base,
                         decode(p_cceconf,'6',trunc(dgerapaga),'7',trunc(dgerapaga),decode(nvl(cprtdtxmen,'1'),'1',decode(ctipodadpg,'P', dinicpaga,'R',dinicpaga,dinicdadpg),'2',trunc(hsspaga.dgerapaga),'3',hsspaga.dvencpaga, '4', hsspaga.dinicpaga, 'N',trunc(hsspaga.dgerapaga))) competencia_base_rn314,
                         4 sequencia,hssadtpg.nnumetxmen id, CPCTBTXMEN contabiliza, ' ' despesa, ' ' rede, ' ' tipo_despesa,
                         hsstxmen.cdesctxmen descricao,'ADTPG' tipo_dado,
                         to_number(null) id_guia, to_number(null) id_conta, to_number(null) nnparpacon, to_date(null) data_conta, to_number(null) id_prestador,
                         to_number(null) nnumeadpr, ctrectxmen, hsstxmen.cissrtxmen base_iss_faturamento
                    from hsspaga, hssadtpg, hssusua, hssplan, hsstxmen, hssdadpg, hsstitu, hssconge, hsslopg
                   where hsspaga.nnumepaga   = mensalidades.nnumepaga
                     and hsspaga.nnumepaga   = hssadtpg.nnumepaga
                     and hssadtpg.nnumeusua  = hssusua.nnumeusua
                     and hssadtpg.nnumeplan  = hssplan.nnumeplan
                     and hssadtpg.nnumetxmen = hsstxmen.nnumetxmen
                     and hssadtpg.nnumepaga  = hssdadpg.nnumepaga
                     and hssadtpg.nnumeusua  = hssdadpg.nnumeusua
                     and hssadtpg.nnumetxmen = hssdadpg.nnumetxmen
                     and hsspaga.nnumelopg   = hsslopg.nnumelopg
                     and hsslopg.cctb_lopg   = 'S'
                     and hssusua.nnumetitu   = hsstitu.nnumetitu
                     and hsstitu.nnumeconge  = hssconge.nnumeconge(+)) loop

        if reg.cctb_conge = 'S' then
          v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
          v_dados.SEQUENCIA              := reg.SEQUENCIA;
          v_dados.ID                     := reg.ID;
          v_dados.CONTABILIZA            := reg.CONTABILIZA;
          v_dados.DESPESA                := reg.DESPESA;
          v_dados.REDE                   := reg.REDE;
          v_dados.TIPO_DESPESA           := reg.TIPO_DESPESA;
          v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
          v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
          v_dados.CCODIPLAN              := reg.CCODIPLAN;
          v_dados.CDESCPLAN              := reg.CDESCPLAN;
          v_dados.NNUMETITU              := reg.NNUMETITU;
          v_dados.TIPO_PESSOA            := reg.TIPO_PESSOA;
          v_dados.CBENETITU              := reg.CBENETITU;
          v_dados.NATUREZA_BENEFICIARIO  := reg.NATUREZA_BENEFICIARIO;
          v_dados.CNATUTITU              := reg.CNATUTITU;
          v_dados.CMODAPLAN              := reg.CMODAPLAN;
          v_dados.VALOR                  := reg.VALOR;
          v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
          v_dados.DATA_FINAL             := reg.DATA_FINAL;
          v_dados.DATA_CREDITO           := reg.DATA_CREDITO;
          v_dados.ID_USUARIO             := reg.ID_USUARIO;
          v_dados.ID_TITULAR             := reg.ID_TITULAR;
          v_dados.NUTITUSUA              := reg.NUTITUSUA;
          v_dados.ID_ORIGINAL            := reg.ID_ORIGINAL;
          v_dados.DESCRICAO              := reg.DESCRICAO;
          v_dados.TIPO_DADO              := reg.TIPO_DADO;
          v_dados.COMPETENCIA_BASE_RN314 := reg.COMPETENCIA_BASE_RN314;
          v_dados.ID_GUIA                := reg.ID_GUIA;
          v_dados.ID_CONTA               := reg.ID_CONTA;
          v_dados.NNPARPACON             := reg.NNPARPACON;
          v_dados.DATA_CONTA             := reg.DATA_CONTA;
          v_dados.ID_PRESTADOR           := reg.ID_PRESTADOR;
          v_dados.NNUMEADPR              := reg.NNUMEADPR;
          v_dados.CTRECTXMEN             := reg.CTRECTXMEN;
          v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
          v_dados.BASE_ISS_FATURAMENTO   := reg.BASE_ISS_FATURAMENTO;
          v_dados.CCTB_CONGE             := reg.CCTB_CONGE;
          v_dados.CCTB_LOPG              := reg.CCTB_LOPG;
          v_dados.NNUMECONT              := reg.NNUMECONT;
          v_dados.CFLAGPAGA              := reg.CFLAGPAGA;
          v_dados.CPAGOPAGA              := reg.CPAGOPAGA;
          v_dados.CCOMPPAGA              := reg.CCOMPPAGA;
          v_dados.CSITUTITU              := reg.CSITUTITU;
          v_dados.CANS_PLAN              := reg.CANS_PLAN;
          v_dados.CCINTPAGA              := reg.CCINTPAGA;
          v_dados.CTIPODUSPG             := reg.CTIPODUSPG;
          v_dados.DCANCPAGA              := reg.DCANCPAGA;
          v_dados.DINATPAGA              := reg.DINATPAGA;
          v_dados.DPARCPAGA              := reg.DPARCPAGA;
          v_dados.DGERAPAGA              := reg.DGERAPAGA;
          v_dados.DPAGAPAGA              := reg.DPAGAPAGA;
          v_dados.DVENCPAGA              := reg.DVENCPAGA;
          v_dados.DCONTTITU              := reg.DCONTTITU;
          v_dados.DCREDPAGA              := reg.DCREDPAGA;
          v_dados.DSITUTITU              := reg.DSITUTITU;
          v_dados.COMPETENCIA_BASE       := reg.COMPETENCIA_BASE;
          v_dados.DINICPAGA              := reg.DINICPAGA;
          v_dados.DFINAPAGA              := reg.DFINAPAGA;
          v_dados.DVIGETITU              := reg.DVIGETITU;
          v_dados.NNUMESETOR             := reg.NNUMESETOR;
          v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
          v_dados.NNUMELOPG              := reg.NNUMELOPG;
          v_dados.NNUMECONGE             := reg.NNUMECONGE;
          v_dados.NNUMEESTAB             := reg.NNUMEESTAB;
          v_dados.NENVILOPG              := reg.NENVILOPG;
          v_dados.NNUMEUSUA              := reg.NNUMEUSUA;
          v_dados.NNUMEEMPR              := reg.NNUMEEMPR;
          v_dados.NVENCPAGA              := reg.NVENCPAGA;
          v_dados.NVMENPAGA              := reg.NVMENPAGA;
          v_dados.CANS_TITU              := reg.CANS_TITU;
          pipe row (v_dados);
        end if;
      end loop;

    end loop;
  end Fun_Comp_Aditivo;

  function Fun_Comp_Acres_Desc(p_DataInicio in Date , p_DataFim in Date, p_cceconf in varchar2, p_TipoPag  in varchar2 default null, p_IdPaga in number default null, p_Quadro in varchar2 default null) return typ_tb_ctb_ce_composicao pipelined as

  v_dados              typ_ctb_ce_composicao;
  v_cconceitoplanocont varchar2(1);
  begin
    v_cconceitoplanocont  := nvl(parametro_string('CCONCEITO_PLANO_CONT'),'C');
    for mensalidades in (select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro is null
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                         from hssadpag, hssadpr
                                        where hssadpag.nnumepaga = hsspaga.nnumepaga
                                          and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                          and hssadpr.nnumea550r is not null
                                          and decode(p_cceconf,'8',dinicpaga,
                                                               '9',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga, trunc(dgerapaga)),
                                                               '10',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga, trunc(dgerapaga)),
                                                                trunc(dgerapaga)) >= p_DataInicio
                                          and decode(p_cceconf,'8',dinicpaga,
                                                               '9',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                               '10',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                               trunc(dgerapaga)) < p_DataFim + 1
                                          and hssadpr.nnumea550r is not null)
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '0'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                         from hssadpag, hssadpr
                                        where hssadpag.nnumepaga = hsspaga.nnumepaga
                                          and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                          and hssadpr.nnumea550r is not null
                                          and decode(p_cceconf,'8',dinicpaga,
                                                               '9',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga, trunc(dgerapaga)),
                                                               '10',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga, trunc(dgerapaga)),
                                                               trunc(dgerapaga)) >= p_DataInicio
                                          and decode(p_cceconf,'8',dinicpaga,
                                                               '9',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga, trunc(dgerapaga)),
                                                               '10',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga, trunc(dgerapaga)),
                                                               trunc(dgerapaga)) < p_DataFim + 1)
                            and ((hsspaga.cpagopaga = 'N') or (hsspaga.cpagopaga = 'S' and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) > p_DataFim))
                            and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                            and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                            and ((hsspaga.dparcpaga is null) or (hsspaga.dparcpaga > p_DataFim))
                            and ((hsspaga.cflagpaga <> 'P') or ((hsspaga.cflagpaga = 'P' and hsspaga.dgerapaga < p_DataFim + 1)))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '2'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                                     from hssadpag, hssadpr
                                                    where hssadpag.nnumepaga = hsspaga.nnumepaga
                                                      and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                                      and hssadpr.nnumea550r is not null
                                                      and decode(p_cceconf,'8',dinicpaga,
                                                                           '9',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga, trunc(dgerapaga)),
                                                                           '10',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga, trunc(dgerapaga)),
                                                                           trunc(dgerapaga)) > p_DataFim)
                            and (hsspaga.cpagopaga = 'S' and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim +1)
                            and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                            and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                            and ((hsspaga.dparcpaga is null) or (hsspaga.dparcpaga > p_DataFim))
                            and ((hsspaga.cflagpaga <> 'P') or ((hsspaga.cflagpaga = 'P' and hsspaga.dgerapaga < p_DataFim + 1)))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '3'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssadpr
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpr.nnumea550r is not null
                                           and ((hsspaga.cpagopaga = 'N' and decode(p_cceconf,'8',dinicpaga,
                                                                                              '9',decode(ctprdadpr,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                                              '10',decode(ctprdadpr,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                                              trunc(dgerapaga)) < p_DataFim + 1 ) or
                                                (hsspaga.cpagopaga = 'S' and decode(p_cceconf,'8',dinicpaga,
                                                                                              '9',decode(ctprdadpr,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                                              '10',decode(ctprdadpr,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                                              trunc(dgerapaga)) < p_DataFim + 1 and
                                                 (decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) > p_DataFim or
                                                  decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim + 1 and
                                                  decode(p_cceconf,'8',dinicpaga,
                                                                   '9',decode(ctprdadpr,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                   '10',decode(ctprdadpr,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                   trunc(dgerapaga)) > p_DataFim))))
                            and decode(p_cceconf,'8',nvl(dinicpaga,dgerapaga),'9',dgerapaga,'10',dgerapaga) < p_DataFim + 1
                            and dgerapaga < p_DataFim + 1
                            and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                            and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                            and ((hsspaga.dparcpaga is null) or (hsspaga.dparcpaga > p_DataFim))
                            and ((hsspaga.cflagpaga <> 'P') or
                                 ((hsspaga.cflagpaga = 'P') and (hsspaga.dgerapaga < p_DataFim + 1) ))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '4'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssadpr
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpr.nnumea550r is not null)
                            and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) >= p_DataInicio
                            and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim + 1
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '5'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssadpr
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpr.nnumea550r is not null
                                           and decode(p_TipoPag,'V',dvencpaga,'G',dgerapaga,'P',dpagapaga,decode(p_cceconf,'8',dinicpaga,'9',trunc(dgerapaga),'10',trunc(dgerapaga))) >= p_DataInicio
                                           and decode(p_TipoPag,'V',dvencpaga,'G',dgerapaga,'P',dpagapaga,decode(p_cceconf,'8',dinicpaga,'9',trunc(dgerapaga),'10',trunc(dgerapaga))) < p_DataFim + 1)
                         union all
                         select hsspaga.nnumepaga
                          from hsspaga
                         where (p_Quadro = '6' or p_Quadro = '10')
                           and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                           and exists (select hssadpag.nnumepaga
                                         from hssadpag, hssadpr
                                        where hssadpag.nnumepaga = hsspaga.nnumepaga
                                          and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                          and hssadpr.nnumea550r is not null
                                          and decode(p_cceconf,'8',dinicpaga,
                                                               '9',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                               '10',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                               trunc(dgerapaga)) >= p_DataInicio
                                          and decode(p_cceconf,'8',dinicpaga,
                                                               '9',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                               '10',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                               trunc(dgerapaga)) < p_DataFim + 1
                                          and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga >= decode(p_cceconf,'8',dinicpaga,
                                                                                                                     '9',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                                                                     '10',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                                                                     trunc(dgerapaga))))
                                          and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga >= decode(p_cceconf,'8',dinicpaga,
                                                                                                                     '9',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                                                                     '10',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                                                                     trunc(dgerapaga)))))
                           and hsspaga.cflagpaga <> 'P'
                           and hsspaga.corigpaga <> 'D'
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '8'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssadpr
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpr.nnumea550r is not null)
                        and hsspaga.dcancpaga >= p_DataInicio
                        and hsspaga.dcancpaga < p_DataFim + 1
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '9'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssadpr
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpr.nnumea550r is not null)
                            and hsspaga.dinatpaga >= p_DataInicio
                            and hsspaga.dinatpaga < p_DataFim + 1) loop

      --Acrescimo e Desconto com Ligação do Usuario AJIUS**********
      --Acrescimos e descontos que sao utilizados para cobrar a Unimed de fora que atendeu
      --o beneficiario da unimed onde o mesmo pertence e o atendimento foi glosado, discutido no AJIUS
      --e o resultado foi favoravel a Unimed que e dona do beneficiario
      --o campo ID e preenchido para ser utilizado no parametro id_item da funcao conta_contabil_mensalidade
      for reg in (select hsspaga.nnumepaga, hsspaga.dcredpaga data_credito,        hsspaga.nvencpaga, hsspaga.nvmenpaga,
                         hsspaga.cflagpaga,  hsspaga.cpagopaga, hsspaga.ccomppaga, hsspaga.dcancpaga, hsspaga.dinatpaga, hsspaga.dparcpaga,
                         hsspaga.dpagapaga,  hsspaga.dvencpaga, hsspaga.ndocupaga, hsspaga.dgerapaga, hsspaga.ccintpaga, hsspaga.nutitusua,
                         hsspaga.dcredpaga,  hsspaga.dinicpaga, hsspaga.dfinapaga, hsspaga.nnumeusua, hsspaga.nnumesetor, hsspaga.nenvilopg,
                         hssadpr.nrefeusua id_usuario,
                         hsspaga.nnumeusua id_titular,
                         hssplan.nnumeplan,
                         case
                           when beneficiario.fun_usuario_habitual(hssadpr.nrefeusua,hsslote.dcomplote,hsscont.nlocapres) = 'S' then
                                fun_conf_habitual (hssadpr.nnumecont,hssadpr.nrefeusua,hsslote.dcomplote, 'LEI')
                           else
                             hssplan.clei_plan
                         end clei_plan,
                         case
                           when beneficiario.fun_usuario_habitual(hssadpr.nrefeusua,hsslote.dcomplote,hsscont.nlocapres) = 'S' then
                                fun_conf_habitual (hssadpr.nnumecont,hssadpr.nrefeusua,hsslote.dcomplote, 'COBERTURA')
                           else
                             hssplan.ccobeplan
                         end ccobeplan,
                         hssplan.ccodiplan,
                         hssplan.cdescplan,
                         case
                           when beneficiario.fun_usuario_habitual(hssadpr.nrefeusua,hsslote.dcomplote,hsscont.nlocapres) = 'S' then
                                fun_conf_habitual (hssadpr.nnumecont,hssadpr.nrefeusua,hsslote.dcomplote, 'MODALIDADE')
                           else
                             hssplan.cmodaplan
                         end cmodaplan,
                         hssplan.cans_plan,
                         nvl(hssadpag.nvaloadpag,0) valor,to_char(null) ctipoduspg,
                         decode(p_cceconf,'8',hsspaga.dinicpaga,
                                          '9',decode(ctprdadpr,'M',hsspaga.dinicpaga,'R',hsspaga.dinicpaga,trunc(hsspaga.dgerapaga)),
                                          '10',decode(ctprdadpr,'M',hsspaga.dinicpaga,'R',hsspaga.dinicpaga,trunc(hsspaga.dgerapaga)),
                                          trunc(hsspaga.dgerapaga)) data_inicial,
                         decode(p_cceconf,'8',hsspaga.dinicpaga,
                                          '9',decode(ctprdadpr,'M',hsspaga.dinicpaga,'R',hsspaga.dinicpaga,trunc(hsspaga.dgerapaga)),
                                          '10',decode(ctprdadpr,'M',hsspaga.dinicpaga,'R',hsspaga.dinicpaga,trunc(hsspaga.dgerapaga)),
                                          trunc(hsspaga.dgerapaga)) data_final,
                         hssadpag.norippaga id_original,
                         hsstitu.csitutitu,  hsstitu.dconttitu,
                         case
                            when hsspaga.cflagpaga = '5' then --Mensalidade AJIUS
                              hsspaga.nnumetitu
                            else
                              hsstitu.nnumetitu
                          end nnumetitu,
                         hsstitu.dsitutitu, hsstitu.nnumeconge, hsspaga.nnumeestab, hsstitu.nnumeempr, hsstitu.dvigetitu, hsstitu.cans_titu,
                         decode(nvl(cbenetitu,'1'),'1','B','2','B','3',decode(beneficiario.fun_usuario_habitual(hssadpr.nrefeusua,hsslote.dcomplote,hsscont.nlocapres),'S','H','C'),'5','5','6','F') cbenetitu, hsstitu.cbenetitu natureza_beneficiario,
                         case
                           when beneficiario.fun_usuario_habitual(hssadpr.nrefeusua,hsslote.dcomplote,hsscont.nlocapres) = 'S' then
                                fun_conf_habitual (hssadpr.nnumecont,hssadpr.nrefeusua,hsslote.dcomplote, 'NATUREZA')
                           else
                             hsstitu.cnatutitu
                         end cnatutitu,
                         case when v_cconceitoplanocont = 'C' then
                                decode(hsstitu.nnumeempr,null,'PF',decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                              when v_cconceitoplanocont = 'P' then
                                decode(hsstitu.nnumeempr,null,decode(cnatutitu,'3','PJ','4','PJ','PF'),decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                         end tipo_pessoa, ctprdadpr,
                         nvl(hssconge.cctb_conge,'S') cctb_conge,
                         hsslopg.nnumelopg, hsslopg.cctb_lopg,hsslopg.nnumecont,
                         decode(p_cceconf,'8',nvl(hsspaga.dinicpaga,hsspaga.dgerapaga),'9',hsspaga.dgerapaga,'10',hsspaga.dgerapaga) competencia_base,
                         decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),
                                          '7',trunc(hsspaga.dgerapaga),
                                          '8',hsspaga.dinicpaga,
                                          '9',decode(ctprdadpr,'M',hsspaga.dinicpaga,'R',hsspaga.dinicpaga,trunc(hsspaga.dgerapaga)),
                                          '10',decode(ctprdadpr,'M',hsspaga.dinicpaga,'R',hsspaga.dinicpaga,trunc(hsspaga.dgerapaga)),
                                          trunc(hsspaga.dgerapaga)) competencia_base_rn314,
                         15 sequencia,decode(hssadpr.nrefeusua,null,hssadpr.nnumeeven,hssadpr.nnumetitu) id, nvl(fineven.cctb_even,'S') contabiliza, ' ' despesa, nvl(rede_evento_conhecido(hssadpr.nnumecont),nvl(credeadpr,'I')) rede, cdespadpr tipo_despesa,
                         NVL(fineven.cdesceven,'Acréscimos/descontos') descricao,'ADPAG' tipo_dado,
                         hssadpr.nnumeguia id_guia, hssadpr.nnumecont id_conta, to_number(null) nnparpacon, to_date(null) data_conta, to_number(null) id_prestador,
                         hssadpag.nnumeadpr, 'A' ctrectxmen, fineven.cissreven base_iss_faturamento
                    from hsspaga, hssadpag, fineven, hssadpr, hsstitu, hssusua, hssplan, hssconge, hsslopg,hsscont,hsslote
                   where hsspaga.nnumepaga   = mensalidades.nnumepaga
                     and hsspaga.nnumepaga   = hssadpag.nnumepaga
                        and hsspaga.nnumelopg = hsslopg.nnumelopg
                        and hsslopg.cctb_lopg   = 'S'
                     and hssadpag.nnumeeven  = fineven.nnumeeven(+)
                     and hssadpag.nnumeadpr  = hssadpr.nnumeadpr
                     and hssadpr.nrefeusua   = hssusua.nnumeusua(+)
                     and hssusua.nnumetitu   = hsstitu.nnumetitu(+)
                        and hsstitu.nnumeconge = hssconge.nnumeconge(+)
                     and hssusua.nnumeplan   = hssplan.nnumeplan(+)
                     and hssadpr.nnumecont  = hsscont.nnumecont(+)
                     and hsscont.nnumelote  = hsslote.nnumelote(+)
                     and hssadpr.nnumea550r is not null) loop

        if reg.cctb_conge = 'S' then
          v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
          v_dados.SEQUENCIA              := reg.SEQUENCIA;
          v_dados.ID                     := reg.ID;
          v_dados.CONTABILIZA            := reg.CONTABILIZA;
          v_dados.DESPESA                := reg.DESPESA;
          v_dados.REDE                   := reg.REDE;
          v_dados.TIPO_DESPESA           := reg.TIPO_DESPESA;
          v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
          v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
          v_dados.CCODIPLAN              := reg.CCODIPLAN;
          v_dados.CDESCPLAN              := reg.CDESCPLAN;
          v_dados.NNUMETITU              := reg.NNUMETITU;
          v_dados.TIPO_PESSOA            := reg.TIPO_PESSOA;
          v_dados.CBENETITU              := reg.CBENETITU;
          v_dados.NATUREZA_BENEFICIARIO  := reg.NATUREZA_BENEFICIARIO;
          v_dados.CNATUTITU              := reg.CNATUTITU;
          v_dados.CMODAPLAN              := reg.CMODAPLAN;
          v_dados.VALOR                  := reg.VALOR;
          v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
          v_dados.DATA_FINAL             := reg.DATA_FINAL;
          v_dados.DATA_CREDITO           := reg.DATA_CREDITO;
          v_dados.ID_USUARIO             := reg.ID_USUARIO;
          v_dados.ID_TITULAR             := reg.ID_TITULAR;
          v_dados.NUTITUSUA              := reg.NUTITUSUA;
          v_dados.ID_ORIGINAL            := reg.ID_ORIGINAL;
          v_dados.DESCRICAO              := reg.DESCRICAO;
          v_dados.TIPO_DADO              := reg.TIPO_DADO;
          v_dados.COMPETENCIA_BASE_RN314 := reg.COMPETENCIA_BASE_RN314;
          v_dados.ID_GUIA                := reg.ID_GUIA;
          v_dados.ID_CONTA               := reg.ID_CONTA;
          v_dados.NNPARPACON             := reg.NNPARPACON;
          v_dados.DATA_CONTA             := reg.DATA_CONTA;
          v_dados.ID_PRESTADOR           := reg.ID_PRESTADOR;
          v_dados.NNUMEADPR              := reg.NNUMEADPR;
          v_dados.CTRECTXMEN             := reg.CTRECTXMEN;
          v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
          v_dados.BASE_ISS_FATURAMENTO   := reg.BASE_ISS_FATURAMENTO;
          v_dados.CCTB_CONGE             := reg.CCTB_CONGE;
          v_dados.CCTB_LOPG              := reg.CCTB_LOPG;
          v_dados.NNUMECONT              := reg.NNUMECONT;
          v_dados.CFLAGPAGA              := reg.CFLAGPAGA;
          v_dados.CPAGOPAGA              := reg.CPAGOPAGA;
          v_dados.CCOMPPAGA              := reg.CCOMPPAGA;
          v_dados.CSITUTITU              := reg.CSITUTITU;
          v_dados.CANS_PLAN              := reg.CANS_PLAN;
          v_dados.CCINTPAGA              := reg.CCINTPAGA;
          v_dados.CTIPODUSPG             := reg.CTIPODUSPG;
          v_dados.DCANCPAGA              := reg.DCANCPAGA;
          v_dados.DINATPAGA              := reg.DINATPAGA;
          v_dados.DPARCPAGA              := reg.DPARCPAGA;
          v_dados.DGERAPAGA              := reg.DGERAPAGA;
          v_dados.DPAGAPAGA              := reg.DPAGAPAGA;
          v_dados.DVENCPAGA              := reg.DVENCPAGA;
          v_dados.DCONTTITU              := reg.DCONTTITU;
          v_dados.DCREDPAGA              := reg.DCREDPAGA;
          v_dados.DSITUTITU              := reg.DSITUTITU;
          v_dados.COMPETENCIA_BASE       := reg.COMPETENCIA_BASE;
          v_dados.DINICPAGA              := reg.DINICPAGA;
          v_dados.DFINAPAGA              := reg.DFINAPAGA;
          v_dados.DVIGETITU              := reg.DVIGETITU;
          v_dados.NNUMESETOR             := reg.NNUMESETOR;
          v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
          v_dados.NNUMELOPG              := reg.NNUMELOPG;
          v_dados.NNUMECONGE             := reg.NNUMECONGE;
          v_dados.NNUMEESTAB             := reg.NNUMEESTAB;
          v_dados.NENVILOPG              := reg.NENVILOPG;
          v_dados.NNUMEUSUA              := reg.NNUMEUSUA;
          v_dados.NNUMEEMPR              := reg.NNUMEEMPR;
          v_dados.NVENCPAGA              := reg.NVENCPAGA;
          v_dados.NVMENPAGA              := reg.NVMENPAGA;
          v_dados.CANS_TITU              := reg.CANS_TITU;
          v_dados.POOL_DE_RISCO          := FUN_CONTRATO_POOL_DE_RISCO(reg.NNUMETITU, reg.COMPETENCIA_BASE_RN314);
          pipe row (v_dados);
        end if;
      end loop;
    end loop;

    for mensalidades in (select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro is null
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssadpr
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpr.nnumea550r is null
                                           and hssadpr.nrefeusua is null
                                           and decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga)) >= p_DataInicio
                                           and decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga)) < p_DataFim + 1
                                           and (hssadpag.nnumepaga,hssadpag.nnumeadpr) not in (select nnumepaga, nnumeadpr
                                                                                               from hssaddpg
                                                                                              where hssadpag.nnumepaga = hssaddpg.nnumepaga
                                                                                                and hssadpag.nnumeadpr = hssaddpg.nnumeadpr))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '0'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssadpr
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpr.nnumea550r is null
                                           and hssadpr.nrefeusua is null
                                           and (hssadpag.nnumepaga,hssadpag.nnumeadpr) not in (select nnumepaga, nnumeadpr
                                                                                                from hssaddpg
                                                                                               where hssadpag.nnumepaga = hssaddpg.nnumepaga
                                                                                                 and hssadpag.nnumeadpr = hssaddpg.nnumeadpr))
                            and decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga)) >= p_DataInicio
                            and decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga)) < p_DataFim + 1
                            and ((hsspaga.cpagopaga = 'N') or (hsspaga.cpagopaga = 'S' and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) > p_DataFim))
                            and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                            and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                            and ((hsspaga.dparcpaga is null) or (hsspaga.dparcpaga > p_DataFim))
                            and ((hsspaga.cflagpaga <> 'P') or ((hsspaga.cflagpaga = 'P') and (hsspaga.dgerapaga < p_DataFim + 1)))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '2'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssadpr
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpr.nnumea550r is null
                                           and hssadpr.nrefeusua is null
                                           and (hssadpag.nnumepaga,hssadpag.nnumeadpr) not in (select nnumepaga, nnumeadpr
                                                                                                from hssaddpg
                                                                                               where hssadpag.nnumepaga = hssaddpg.nnumepaga
                                                                                                 and hssadpag.nnumeadpr = hssaddpg.nnumeadpr))
                            and decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga)) > p_DataFim
                            and (hsspaga.cpagopaga = 'S' and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim +1)
                            and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                            and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                            and ((hsspaga.dparcpaga is null) or (hsspaga.dparcpaga > p_DataFim))
                            and ((hsspaga.cflagpaga <> 'P') or ((hsspaga.cflagpaga = 'P') and (hsspaga.dgerapaga < p_DataFim + 1)))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '3'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssadpr
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpr.nnumea550r is null
                                           and hssadpr.nrefeusua is null
                                           and (hssadpag.nnumepaga,hssadpag.nnumeadpr) not in (select nnumepaga, nnumeadpr
                                                                                                 from hssaddpg
                                                                                                where hssadpag.nnumepaga = hssaddpg.nnumepaga
                                                                                                  and hssadpag.nnumeadpr = hssaddpg.nnumeadpr)
                                           and (((hsspaga.cpagopaga = 'N') and (decode(p_cceconf,'8',dinicpaga,'9',trunc(dgerapaga),trunc(dgerapaga)) < p_DataFim + 1 )) or
                                                ((hsspaga.cpagopaga = 'S') and (decode(p_cceconf,'8',dinicpaga,'9',trunc(dgerapaga),trunc(dgerapaga)) < p_DataFim + 1) and ((decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) > p_DataFim) or
                                                                                                                                                                             (decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim + 1) and (decode(p_cceconf,'8',dinicpaga,'9',trunc(dgerapaga),trunc(dgerapaga)) > p_DataFim)))))
                            and decode(p_cceconf,'8',nvl(dinicpaga,dgerapaga),'9',dgerapaga,'10',dgerapaga) < p_DataFim + 1
                            and dgerapaga < p_DataFim + 1
                            and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                            and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                            and ((hsspaga.dparcpaga is null) or (hsspaga.dparcpaga > p_DataFim))
                            and ((hsspaga.cflagpaga <> 'P') or
                                ((hsspaga.cflagpaga = 'P') and (hsspaga.dgerapaga < p_DataFim + 1) ))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '4'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssadpr
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpr.nnumea550r is null
                                           and hssadpr.nrefeusua is null
                                           and (hssadpag.nnumepaga,hssadpag.nnumeadpr) not in (select nnumepaga, nnumeadpr
                                                                                                from hssaddpg
                                                                                               where hssadpag.nnumepaga = hssaddpg.nnumepaga
                                                                                                 and hssadpag.nnumeadpr = hssaddpg.nnumeadpr))
                            and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) >= p_DataInicio
                            and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim + 1
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '5'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssadpr
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpr.nnumea550r is null
                                           and hssadpr.nrefeusua is null
                                           and (hssadpag.nnumepaga,hssadpag.nnumeadpr) not in (select nnumepaga, nnumeadpr
                                                                                                from hssaddpg
                                                                                               where hssadpag.nnumepaga = hssaddpg.nnumepaga
                                                                                                 and hssadpag.nnumeadpr = hssaddpg.nnumeadpr))
                            and decode(p_TipoPag,'V',dvencpaga,'G',dgerapaga,'P',dpagapaga,decode(p_cceconf,'8',dinicpaga,'9',trunc(dgerapaga),'10',trunc(dgerapaga))) >= p_DataInicio
                            and decode(p_TipoPag,'V',dvencpaga,'G',dgerapaga,'P',dpagapaga,decode(p_cceconf,'8',dinicpaga,'9',trunc(dgerapaga),'10',trunc(dgerapaga))) < p_DataFim + 1
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where (p_Quadro = '6' or p_Quadro = '10')
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssadpr
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpr.nnumea550r is null
                                           and hssadpr.nrefeusua is null
                                           and (hssadpag.nnumepaga,hssadpag.nnumeadpr) not in (select nnumepaga, nnumeadpr
                                                                                                from hssaddpg
                                                                                               where hssadpag.nnumepaga = hssaddpg.nnumepaga
                                                                                                 and hssadpag.nnumeadpr = hssaddpg.nnumeadpr))
                            and hsspaga.cflagpaga <> 'P'
                            and hsspaga.corigpaga <> 'D'
                            and decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga)) >= p_DataInicio
                            and decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga)) < p_DataFim + 1
                            and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga >= decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga))))
                            and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga >= decode(p_cceconf,'8',dinicpaga,trunc(dgerapaga))))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '8'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssadpr
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpr.nnumea550r is null
                                           and hssadpr.nrefeusua is null
                                           and (hssadpag.nnumepaga,hssadpag.nnumeadpr) not in (select nnumepaga, nnumeadpr
                                                                                                from hssaddpg
                                                                                               where hssadpag.nnumepaga = hssaddpg.nnumepaga
                                                                                                 and hssadpag.nnumeadpr = hssaddpg.nnumeadpr))
                            and hsspaga.dcancpaga >= p_DataInicio
                            and hsspaga.dcancpaga < p_DataFim + 1
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '9'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssadpr
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpr.nnumea550r is null
                                           and hssadpr.nrefeusua is null
                                           and (hssadpag.nnumepaga,hssadpag.nnumeadpr) not in (select nnumepaga, nnumeadpr
                                                                                                from hssaddpg
                                                                                               where hssadpag.nnumepaga = hssaddpg.nnumepaga
                                                                                                 and hssadpag.nnumeadpr = hssaddpg.nnumeadpr))
                            and hsspaga.dinatpaga >= p_DataInicio
                            and hsspaga.dinatpaga < p_DataFim + 1) loop

      --Acrescimo e Desconto sem Ligação do Usuario
      for reg in (select hsspaga.nnumepaga,  hsspaga.dcredpaga data_credito,       hsspaga.nvencpaga, hsspaga.nvmenpaga,
                         hsspaga.cflagpaga,  hsspaga.cpagopaga, hsspaga.ccomppaga, hsspaga.dcancpaga, hsspaga.dinatpaga, hsspaga.dparcpaga,
                         hsspaga.dpagapaga,  hsspaga.dvencpaga, hsspaga.ndocupaga, hsspaga.dgerapaga, hsspaga.ccintpaga, hsspaga.nutitusua,
                         hsspaga.dcredpaga,  hsspaga.dinicpaga, hsspaga.dfinapaga, hsspaga.nnumeusua, hsspaga.nnumesetor, hsspaga.nenvilopg,
                         hsspaga.nnumeusua id_usuario,
                         hsspaga.nnumeusua id_titular,
                         hssplan.nnumeplan, hssplan.clei_plan, hssplan.ccobeplan, hssplan.ccodiplan,
                         hssplan.cdescplan, hssplan.cmodaplan, hssplan.cans_plan,
                         nvl(hssadpag.nvaloadpag,0) valor,to_char(null) ctipoduspg,
                         decode(p_cceconf,'8',hsspaga.dinicpaga,'9',trunc(hsspaga.dgerapaga),trunc(hsspaga.dgerapaga)) data_inicial,
                         decode(p_cceconf,'8',hsspaga.dinicpaga,'9',trunc(hsspaga.dgerapaga),trunc(hsspaga.dgerapaga)) data_final,
                         hssadpag.norippaga id_original,
                         hsstitu.csitutitu,  hsstitu.dconttitu,  hsstitu.nnumetitu, hsstitu.dsitutitu,
                         hsstitu.nnumeconge, hsspaga.nnumeestab, hsstitu.nnumeempr, hsstitu.dvigetitu, hsstitu.cans_titu,
                         decode(nvl(hsstitu.cbenetitu,'1'),'1','B','2','B','3','C','5','5','6','F') cbenetitu, hsstitu.cbenetitu natureza_beneficiario, hsstitu.cnatutitu,
                         case when v_cconceitoplanocont = 'C' then
                                decode(hsstitu.nnumeempr,null,'PF',decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                              when v_cconceitoplanocont = 'P' then
                                decode(hsstitu.nnumeempr,null,decode(cnatutitu,'3','PJ','4','PJ','PF'),decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                         end tipo_pessoa, ctprdadpr,
                         nvl(hssconge.cctb_conge,'S') cctb_conge,
                         hsslopg.nnumelopg, hsslopg.cctb_lopg,hsslopg.nnumecont,
                         decode(p_cceconf,'8',nvl(hsspaga.dinicpaga,hsspaga.dgerapaga),'9',hsspaga.dgerapaga,'10',hsspaga.dgerapaga) competencia_base,
                         decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),'7',trunc(hsspaga.dgerapaga),'9',trunc(hsspaga.dgerapaga),'10',trunc(hsspaga.dgerapaga),hsspaga.dinicpaga) competencia_base_rn314,
                         7 sequencia,fineven.nnumeeven id, nvl(cctb_even,'S') contabiliza, ' ' despesa, credeadpr rede, cdespadpr tipo_despesa,
                         NVL(fineven.cdesceven,'Acréscimos/descontos') descricao,'ADPAG' tipo_dado,
                         to_number(null) id_guia, to_number(null) id_conta, to_number(null) nnparpacon, to_date(null) data_conta, to_number(null) id_prestador,
                         hssadpag.nnumeadpr, 'A' ctrectxmen, fineven.cissreven base_iss_faturamento
                    from hsspaga, hssadpag, fineven, hssadpr, hsstitu, hssplan, hssconge, hsslopg
                   where hsspaga.nnumepaga   = mensalidades.nnumepaga
                     and hsspaga.nnumepaga   = hssadpag.nnumepaga
                     and hsspaga.nnumelopg   = hsslopg.nnumelopg
                     and hsslopg.cctb_lopg   = 'S'
                     and hssadpag.nnumeeven  = fineven.nnumeeven(+)
                     and hssadpag.nnumeadpr  = hssadpr.nnumeadpr
                     and hssadpr.nrefeusua is null
                     and (hssadpag.nnumepaga,hssadpag.nnumeadpr) not in (select nnumepaga, nnumeadpr
                                                                           from hssaddpg
                                                                          where hssadpag.nnumepaga = hssaddpg.nnumepaga
                                                                            and hssadpag.nnumeadpr = hssaddpg.nnumeadpr)
                     and hssadpr.nnumetitu  = hsstitu.nnumetitu
                     and hsstitu.nnumeconge  = hssconge.nnumeconge(+)
                     and hsstitu.nnumeplan  = hssplan.nnumeplan
                     and hssadpr.nnumea550r is null) loop

        if reg.cctb_conge = 'S' then
          v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
          v_dados.SEQUENCIA              := reg.SEQUENCIA;
          v_dados.ID                     := reg.ID;
          if reg.ctprdadpr = '1' or reg.ctprdadpr = 'M' or reg.ctprdadpr = 'R' then
            v_dados.CONTABILIZA          := 'S';
          else
            v_dados.CONTABILIZA          := reg.CONTABILIZA;
          end if;
          v_dados.DESPESA                := reg.DESPESA;
          v_dados.REDE                   := reg.REDE;
          v_dados.TIPO_DESPESA           := reg.TIPO_DESPESA;
          v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
          v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
          v_dados.CCODIPLAN              := reg.CCODIPLAN;
          v_dados.CDESCPLAN              := reg.CDESCPLAN;
          v_dados.NNUMETITU              := reg.NNUMETITU;
          v_dados.TIPO_PESSOA            := reg.TIPO_PESSOA;
          v_dados.CBENETITU              := reg.CBENETITU;
          v_dados.NATUREZA_BENEFICIARIO  := reg.NATUREZA_BENEFICIARIO;
          v_dados.CNATUTITU              := reg.CNATUTITU;
          v_dados.CMODAPLAN              := reg.CMODAPLAN;
          v_dados.VALOR                  := reg.VALOR;
          v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
          v_dados.DATA_FINAL             := reg.DATA_FINAL;
          v_dados.DATA_CREDITO           := reg.DATA_CREDITO;
          v_dados.ID_USUARIO             := reg.ID_USUARIO;
          v_dados.ID_TITULAR             := reg.ID_TITULAR;
          v_dados.NUTITUSUA              := reg.NUTITUSUA;
          v_dados.ID_ORIGINAL            := reg.ID_ORIGINAL;
          v_dados.DESCRICAO              := reg.DESCRICAO;
          v_dados.TIPO_DADO              := reg.TIPO_DADO;
          v_dados.COMPETENCIA_BASE_RN314 := reg.COMPETENCIA_BASE_RN314;
          v_dados.ID_GUIA                := reg.ID_GUIA;
          v_dados.ID_CONTA               := reg.ID_CONTA;
          v_dados.NNPARPACON             := reg.NNPARPACON;
          v_dados.DATA_CONTA             := reg.DATA_CONTA;
          v_dados.ID_PRESTADOR           := reg.ID_PRESTADOR;
          v_dados.NNUMEADPR              := reg.NNUMEADPR;
          v_dados.CTRECTXMEN             := reg.CTRECTXMEN;
          v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
          v_dados.BASE_ISS_FATURAMENTO   := reg.BASE_ISS_FATURAMENTO;
          v_dados.CCTB_CONGE             := reg.CCTB_CONGE;
          v_dados.CCTB_LOPG              := reg.CCTB_LOPG;
          v_dados.NNUMECONT              := reg.NNUMECONT;
          v_dados.CFLAGPAGA              := reg.CFLAGPAGA;
          v_dados.CPAGOPAGA              := reg.CPAGOPAGA;
          v_dados.CCOMPPAGA              := reg.CCOMPPAGA;
          v_dados.CSITUTITU              := reg.CSITUTITU;
          v_dados.CANS_PLAN              := reg.CANS_PLAN;
          v_dados.CCINTPAGA              := reg.CCINTPAGA;
          v_dados.CTIPODUSPG             := reg.CTIPODUSPG;
          v_dados.DCANCPAGA              := reg.DCANCPAGA;
          v_dados.DINATPAGA              := reg.DINATPAGA;
          v_dados.DPARCPAGA              := reg.DPARCPAGA;
          v_dados.DGERAPAGA              := reg.DGERAPAGA;
          v_dados.DPAGAPAGA              := reg.DPAGAPAGA;
          v_dados.DVENCPAGA              := reg.DVENCPAGA;
          v_dados.DCONTTITU              := reg.DCONTTITU;
          v_dados.DCREDPAGA              := reg.DCREDPAGA;
          v_dados.DSITUTITU              := reg.DSITUTITU;
          v_dados.COMPETENCIA_BASE       := reg.COMPETENCIA_BASE;
          v_dados.DINICPAGA              := reg.DINICPAGA;
          v_dados.DFINAPAGA              := reg.DFINAPAGA;
          v_dados.DVIGETITU              := reg.DVIGETITU;
          v_dados.NNUMESETOR             := reg.NNUMESETOR;
          v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
          v_dados.NNUMELOPG              := reg.NNUMELOPG;
          v_dados.NNUMECONGE             := reg.NNUMECONGE;
          v_dados.NNUMEESTAB             := reg.NNUMEESTAB;
          v_dados.NENVILOPG              := reg.NENVILOPG;
          v_dados.NNUMEUSUA              := reg.NNUMEUSUA;
          v_dados.NNUMEEMPR              := reg.NNUMEEMPR;
          v_dados.NVENCPAGA              := reg.NVENCPAGA;
          v_dados.NVMENPAGA              := reg.NVMENPAGA;
          v_dados.CANS_TITU              := reg.CANS_TITU;
          v_dados.POOL_DE_RISCO          := FUN_CONTRATO_POOL_DE_RISCO(reg.NNUMETITU, reg.COMPETENCIA_BASE_RN314);
          pipe row (v_dados);
        end if;
      end loop;
    end loop;

    --Acrescimo e Desconto sem Ligação do Usuario (Rateio HSSADDPG)
    for mensalidades in (select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro is null
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssaddpg, hssadpr
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpag.nnumepaga = hssaddpg.nnumepaga
                                           and hssadpag.nnumeadpr = hssaddpg.nnumeadpr
                                           and hssadpr.nnumea550r is null
                                           and hssadpr.nrefeusua is null
                                           and decode(p_cceconf,'8',dinicpaga,
                                                                '9',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                '10',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                trunc(dgerapaga)) >= p_DataInicio
                                           and decode(p_cceconf,'8',dinicpaga,
                                                                '9',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                '10',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                trunc(dgerapaga)) < p_DataFim + 1)
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '0'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssaddpg, hssadpr
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpag.nnumepaga = hssaddpg.nnumepaga
                                           and hssadpag.nnumeadpr = hssaddpg.nnumeadpr
                                           and hssadpr.nnumea550r is null
                                           and hssadpr.nrefeusua is null
                                           and decode(p_cceconf,'8',dinicpaga,
                                                                '9',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                '10',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                trunc(dgerapaga)) >= p_DataInicio
                                           and decode(p_cceconf,'8',dinicpaga,
                                                                '9',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                '10',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                trunc(dgerapaga)) < p_DataFim + 1)
                            and ((hsspaga.cpagopaga = 'N') or (hsspaga.cpagopaga = 'S' and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) > p_DataFim))
                            and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                            and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                            and ((hsspaga.dparcpaga is null) or (hsspaga.dparcpaga > p_DataFim))
                            and ((hsspaga.cflagpaga <> 'P') or ((hsspaga.cflagpaga = 'P') and (hsspaga.dgerapaga < p_DataFim + 1)))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '2'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssaddpg, hssadpr
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpag.nnumepaga = hssaddpg.nnumepaga
                                           and hssadpag.nnumeadpr = hssaddpg.nnumeadpr
                                           and hssadpr.nnumea550r is null
                                           and hssadpr.nrefeusua is null
                                           and decode(p_cceconf,'8',dinicpaga,
                                                                '9',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                '10',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                trunc(dgerapaga)) > p_DataFim)
                            and ((hsspaga.cpagopaga = 'S') and (decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim +1))
                            and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                            and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                            and ((hsspaga.dparcpaga is null) or (hsspaga.dparcpaga > p_DataFim))
                            and ((hsspaga.cflagpaga <> 'P') or ((hsspaga.cflagpaga = 'P') and (hsspaga.dgerapaga < p_DataFim + 1)))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '3'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssaddpg, hssadpr
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpag.nnumepaga = hssaddpg.nnumepaga
                                           and hssadpag.nnumeadpr = hssaddpg.nnumeadpr
                                           and hssadpr.nnumea550r is null
                                           and hssadpr.nrefeusua is null
                                           and ((hsspaga.cpagopaga = 'N' and decode(p_cceconf,'8',dinicpaga,
                                                                                              '9',decode(ctprdadpr,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                                              '10',decode(ctprdadpr,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                                              trunc(dgerapaga)) < p_DataFim + 1 ) or
                                                (hsspaga.cpagopaga = 'S' and decode(p_cceconf,'8',dinicpaga,
                                                                                              '9',decode(ctprdadpr,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                                              '10',decode(ctprdadpr,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                                              trunc(dgerapaga)) < p_DataFim + 1 and
                                                 (decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) > p_DataFim or
                                                  decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim + 1 and
                                                  decode(p_cceconf,'8',dinicpaga,
                                                                   '9',decode(ctprdadpr,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                   '10',decode(ctprdadpr,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                   trunc(dgerapaga)) > p_DataFim))))
                            and decode(p_cceconf,'8',nvl(dinicpaga,dgerapaga),'9',dgerapaga,'10',dgerapaga) < p_DataFim + 1
                            and dgerapaga < p_DataFim + 1
                            and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                            and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                            and ((hsspaga.dparcpaga is null) or (hsspaga.dparcpaga > p_DataFim))
                            and ((hsspaga.cflagpaga <> 'P') or
                                 ((hsspaga.cflagpaga = 'P') and (hsspaga.dgerapaga < p_DataFim + 1) ))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '4'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssaddpg, hssadpr
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpag.nnumepaga = hssaddpg.nnumepaga
                                           and hssadpag.nnumeadpr = hssaddpg.nnumeadpr
                                           and hssadpr.nnumea550r is null
                                           and hssadpr.nrefeusua is null)
                            and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) >= p_DataInicio
                            and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim + 1
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '5'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssaddpg, hssadpr
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpag.nnumepaga = hssaddpg.nnumepaga
                                           and hssadpag.nnumeadpr = hssaddpg.nnumeadpr
                                           and hssadpr.nnumea550r is null
                                           and hssadpr.nrefeusua is null)
                            and decode(p_TipoPag,'V',dvencpaga,'G',dgerapaga,'P',dpagapaga,decode(p_cceconf,'8',dinicpaga,'9',trunc(dgerapaga),'10',trunc(dgerapaga))) >= p_DataInicio
                            and decode(p_TipoPag,'V',dvencpaga,'G',dgerapaga,'P',dpagapaga,decode(p_cceconf,'8',dinicpaga,'9',trunc(dgerapaga),'10',trunc(dgerapaga))) < p_DataFim + 1
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where (p_Quadro = '6' or p_Quadro = '10')
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssaddpg, hssadpr
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpag.nnumepaga = hssaddpg.nnumepaga
                                           and hssadpag.nnumeadpr = hssaddpg.nnumeadpr
                                           and hssadpr.nnumea550r is null
                                           and hssadpr.nrefeusua is null
                                           and decode(p_cceconf,'8',dinicpaga,
                                                                '9',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                '10',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                trunc(dgerapaga)) >= p_DataInicio
                                           and decode(p_cceconf,'8',dinicpaga,
                                                                '9',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                '10',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                trunc(dgerapaga)) < p_DataFim + 1
                                           and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga >= decode(p_cceconf,'8',dinicpaga,
                                                                                                                      '9',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                                                                      '10',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                                                                      trunc(dgerapaga))))
                                           and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga >= decode(p_cceconf,'8',dinicpaga,
                                                                                                                      '9',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                                                                      '10',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                                                                      trunc(dgerapaga)))))
                            and hsspaga.cflagpaga <> 'P'
                            and hsspaga.corigpaga <> 'D'
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '8'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssaddpg, hssadpr
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpag.nnumepaga = hssaddpg.nnumepaga
                                           and hssadpag.nnumeadpr = hssaddpg.nnumeadpr
                                           and hssadpr.nnumea550r is null
                                           and hssadpr.nrefeusua is null)
                            and hsspaga.dcancpaga >= p_DataInicio
                            and hsspaga.dcancpaga < p_DataFim + 1
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '9'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssaddpg, hssadpr
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpag.nnumepaga = hssaddpg.nnumepaga
                                           and hssadpag.nnumeadpr = hssaddpg.nnumeadpr
                                           and hssadpr.nnumea550r is null
                                           and hssadpr.nrefeusua is null)
                        and hsspaga.dinatpaga >= p_DataInicio
                            and hsspaga.dinatpaga < p_DataFim + 1) loop

      for reg in (select hsspaga.nnumepaga,  hsspaga.dcredpaga data_credito,       hsspaga.nvencpaga, hsspaga.nvmenpaga,
                         hsspaga.cflagpaga,  hsspaga.cpagopaga, hsspaga.ccomppaga, hsspaga.dcancpaga, hsspaga.dinatpaga, hsspaga.dparcpaga,
                         hsspaga.dpagapaga,  hsspaga.dvencpaga, hsspaga.ndocupaga, hsspaga.dgerapaga, hsspaga.ccintpaga, hsspaga.nutitusua,
                         hsspaga.dcredpaga,  hsspaga.dinicpaga, hsspaga.dfinapaga, hsspaga.nnumeusua, hsspaga.nnumesetor, hsspaga.nenvilopg,
                         hssaddpg.nnumeusua id_usuario,
                         hsspaga.nnumeusua id_titular,
                         hssplan.nnumeplan, hssplan.clei_plan, hssplan.ccobeplan, hssplan.ccodiplan,
                         hssplan.cdescplan, hssplan.cmodaplan, hssplan.cans_plan,
                         nvl(nvaloaddpg,0) valor, to_char(null) ctipoduspg,
                         decode(p_cceconf,'8',hsspaga.dinicpaga,
                                          '9',decode(hssadpr.ctprdadpr,'M',hsspaga.dinicpaga,'R',hsspaga.dinicpaga,trunc(hsspaga.dgerapaga)),
                                          '10',decode(hssadpr.ctprdadpr,'M',hsspaga.dinicpaga,'R',hsspaga.dinicpaga,trunc(hsspaga.dgerapaga)),
                                          trunc(hsspaga.dgerapaga)) data_inicial,
                         decode(p_cceconf,'8',hsspaga.dinicpaga,
                                          '9',decode(hssadpr.ctprdadpr,'M',hsspaga.dinicpaga,'R',hsspaga.dinicpaga,trunc(hsspaga.dgerapaga)),
                                          '10',decode(hssadpr.ctprdadpr,'M',hsspaga.dinicpaga,'R',hsspaga.dinicpaga,trunc(hsspaga.dgerapaga)),
                                          trunc(hsspaga.dgerapaga)) data_final,
                         hssadpag.norippaga id_original,
                         hsstitu.csitutitu,  hsstitu.dconttitu,  hsstitu.nnumetitu, hsstitu.dsitutitu,
                         hsstitu.nnumeconge, hsspaga.nnumeestab, hsstitu.nnumeempr, hsstitu.dvigetitu, hsstitu.cans_titu,
                         decode(nvl(hsstitu.cbenetitu,'1'),'1','B','2','B','3','C','5','5','6','F') cbenetitu, hsstitu.cbenetitu natureza_beneficiario, hsstitu.cnatutitu,
                         case when v_cconceitoplanocont = 'C' then
                                decode(hsstitu.nnumeempr,null,'PF',decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                              when v_cconceitoplanocont = 'P' then
                                decode(hsstitu.nnumeempr,null,decode(cnatutitu,'3','PJ','4','PJ','PF'),decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                         end tipo_pessoa, ctprdadpr,
                         nvl(hssconge.cctb_conge,'S') cctb_conge,
                         hsslopg.nnumelopg, hsslopg.cctb_lopg,hsslopg.nnumecont,
                         decode(p_cceconf,'8',nvl(hsspaga.dinicpaga,hsspaga.dgerapaga),'9',hsspaga.dgerapaga,'10',hsspaga.dgerapaga) competencia_base,
                         decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),
                                          '7',trunc(hsspaga.dgerapaga),
                                          '8',hsspaga.dinicpaga,
                                          '9',decode(hssadpr.ctprdadpr,'M',hsspaga.dinicpaga,'R',hsspaga.dinicpaga,trunc(hsspaga.dgerapaga)),
                                          '10',decode(hssadpr.ctprdadpr,'M',hsspaga.dinicpaga,'R',hsspaga.dinicpaga,trunc(hsspaga.dgerapaga)),
                                          trunc(hsspaga.dgerapaga)) competencia_base_rn314,
                         7 sequencia,decode(hssadpr.ctprdadpr,'1',to_number(null),'M',to_number(null),fineven.nnumeeven) id, nvl(fineven.cctb_even,'S') contabiliza, ' ' despesa, hssadpr.credeadpr rede, hssadpr.cdespadpr tipo_despesa,
                         nvl(fineven.cdesceven,'Acréscimos/descontos') descricao,'ADPAG' tipo_dado,
                         to_number(null) id_guia, to_number(null) id_conta, to_number(null) nnparpacon, to_date(null) data_conta, to_number(null) id_prestador,
                         hssadpag.nnumeadpr, 'A' ctrectxmen, fineven.cissreven base_iss_faturamento
                    from hsspaga, hssadpag, hssaddpg, fineven, hssadpr, hsstitu, hssusua, hssplan, hssconge, hsslopg
                   where hsspaga.nnumepaga   = mensalidades.nnumepaga
                     and hsspaga.nnumepaga   = hssadpag.nnumepaga
                        and hsspaga.nnumelopg = hsslopg.nnumelopg
                        and hsslopg.cctb_lopg   = 'S'
                     and hssadpag.nnumeeven  = fineven.nnumeeven(+)
                     and hssadpag.nnumeadpr  = hssadpr.nnumeadpr
                     and hssadpr.nrefeusua is null
                     and hssadpag.nnumepaga  = hssaddpg.nnumepaga
                     and hssadpag.nnumeadpr  = hssaddpg.nnumeadpr
                     and hssaddpg.nnumeusua  = hssusua.nnumeusua
                     and hssadpr.nnumetitu   = hsstitu.nnumetitu
                        and hsstitu.nnumeconge = hssconge.nnumeconge(+)
                     and hssusua.nnumeplan   = hssplan.nnumeplan
                     and hssadpr.nnumea550r is null) loop

        if reg.cctb_conge = 'S' then
          v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
          v_dados.SEQUENCIA              := reg.SEQUENCIA;
          v_dados.ID                     := reg.ID;
          if reg.ctprdadpr = '1' or reg.ctprdadpr = 'M' or reg.ctprdadpr = 'R' then
            v_dados.CONTABILIZA          := 'S';
          else
          v_dados.CONTABILIZA            := reg.CONTABILIZA;
          end if;
          v_dados.DESPESA                := reg.DESPESA;
          v_dados.REDE                   := reg.REDE;
          v_dados.TIPO_DESPESA           := reg.TIPO_DESPESA;
          v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
          v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
          v_dados.CCODIPLAN              := reg.CCODIPLAN;
          v_dados.CDESCPLAN              := reg.CDESCPLAN;
          v_dados.NNUMETITU              := reg.NNUMETITU;
          v_dados.TIPO_PESSOA            := reg.TIPO_PESSOA;
          v_dados.CBENETITU              := reg.CBENETITU;
          v_dados.NATUREZA_BENEFICIARIO  := reg.NATUREZA_BENEFICIARIO;
          v_dados.CNATUTITU              := reg.CNATUTITU;
          v_dados.CMODAPLAN              := reg.CMODAPLAN;
          v_dados.VALOR                  := reg.VALOR;
          v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
          v_dados.DATA_FINAL             := reg.DATA_FINAL;
          v_dados.DATA_CREDITO           := reg.DATA_CREDITO;
          v_dados.ID_USUARIO             := reg.ID_USUARIO;
          v_dados.ID_TITULAR             := reg.ID_TITULAR;
          v_dados.NUTITUSUA              := reg.NUTITUSUA;
          v_dados.ID_ORIGINAL            := reg.ID_ORIGINAL;
          v_dados.DESCRICAO              := reg.DESCRICAO;
          v_dados.TIPO_DADO              := reg.TIPO_DADO;
          v_dados.COMPETENCIA_BASE_RN314 := reg.COMPETENCIA_BASE_RN314;
          v_dados.ID_GUIA                := reg.ID_GUIA;
          v_dados.ID_CONTA               := reg.ID_CONTA;
          v_dados.NNPARPACON             := reg.NNPARPACON;
          v_dados.DATA_CONTA             := reg.DATA_CONTA;
          v_dados.ID_PRESTADOR           := reg.ID_PRESTADOR;
          v_dados.NNUMEADPR              := reg.NNUMEADPR;
          v_dados.CTRECTXMEN             := reg.CTRECTXMEN;
          v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
          v_dados.BASE_ISS_FATURAMENTO   := reg.BASE_ISS_FATURAMENTO;
          v_dados.CCTB_CONGE             := reg.CCTB_CONGE;
          v_dados.CCTB_LOPG              := reg.CCTB_LOPG;
          v_dados.NNUMECONT              := reg.NNUMECONT;
          v_dados.CFLAGPAGA              := reg.CFLAGPAGA;
          v_dados.CPAGOPAGA              := reg.CPAGOPAGA;
          v_dados.CCOMPPAGA              := reg.CCOMPPAGA;
          v_dados.CSITUTITU              := reg.CSITUTITU;
          v_dados.CANS_PLAN              := reg.CANS_PLAN;
          v_dados.CCINTPAGA              := reg.CCINTPAGA;
          v_dados.CTIPODUSPG             := reg.CTIPODUSPG;
          v_dados.DCANCPAGA              := reg.DCANCPAGA;
          v_dados.DINATPAGA              := reg.DINATPAGA;
          v_dados.DPARCPAGA              := reg.DPARCPAGA;
          v_dados.DGERAPAGA              := reg.DGERAPAGA;
          v_dados.DPAGAPAGA              := reg.DPAGAPAGA;
          v_dados.DVENCPAGA              := reg.DVENCPAGA;
          v_dados.DCONTTITU              := reg.DCONTTITU;
          v_dados.DCREDPAGA              := reg.DCREDPAGA;
          v_dados.DSITUTITU              := reg.DSITUTITU;
          v_dados.COMPETENCIA_BASE       := reg.COMPETENCIA_BASE;
          v_dados.DINICPAGA              := reg.DINICPAGA;
          v_dados.DFINAPAGA              := reg.DFINAPAGA;
          v_dados.DVIGETITU              := reg.DVIGETITU;
          v_dados.NNUMESETOR             := reg.NNUMESETOR;
          v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
          v_dados.NNUMELOPG              := reg.NNUMELOPG;
          v_dados.NNUMECONGE             := reg.NNUMECONGE;
          v_dados.NNUMEESTAB             := reg.NNUMEESTAB;
          v_dados.NENVILOPG              := reg.NENVILOPG;
          v_dados.NNUMEUSUA              := reg.NNUMEUSUA;
          v_dados.NNUMEEMPR              := reg.NNUMEEMPR;
          v_dados.NVENCPAGA              := reg.NVENCPAGA;
          v_dados.NVMENPAGA              := reg.NVMENPAGA;
          v_dados.CANS_TITU              := reg.CANS_TITU;
          v_dados.POOL_DE_RISCO          := FUN_CONTRATO_POOL_DE_RISCO(reg.NNUMETITU, reg.COMPETENCIA_BASE_RN314);
          pipe row (v_dados);
        end if;
      end loop;
    end loop;

    --Acrescimo e Desconto com Ligação do Usuario
    for mensalidades in (select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro is null
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssadpr, hssusua
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpr.nnumea550r is null
                                           and hssadpr.nrefeusua = hssusua.nnumeusua
                                           and decode(p_cceconf,'8',dinicpaga,
                                                                '9',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                '10',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                trunc(dgerapaga)) >= p_DataInicio
                                           and decode(p_cceconf,'8',dinicpaga,
                                                                '9',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                '10',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                trunc(dgerapaga)) < p_DataFim + 1)
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '0'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssadpr, hssusua
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpr.nnumea550r is null
                                           and hssadpr.nrefeusua = hssusua.nnumeusua
                                           and decode(p_cceconf,'8',dinicpaga,
                                                                '9',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                '10',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                trunc(dgerapaga)) >= p_DataInicio
                                           and decode(p_cceconf,'8',dinicpaga,
                                                                '9',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                '10',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                trunc(dgerapaga)) < p_DataFim + 1)
                            and ((hsspaga.cpagopaga = 'N') or (hsspaga.cpagopaga = 'S' and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) > p_DataFim))
                            and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                            and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                            and ((hsspaga.dparcpaga is null) or (hsspaga.dparcpaga > p_DataFim))
                            and ((hsspaga.cflagpaga <> 'P') or ((hsspaga.cflagpaga = 'P') and (hsspaga.dgerapaga < p_DataFim + 1)))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '2'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssadpr, hssusua
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpr.nnumea550r is null
                                           and hssadpr.nrefeusua = hssusua.nnumeusua
                                           and decode(p_cceconf,'8',dinicpaga,
                                                                '9',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                '10',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                trunc(dgerapaga)) > p_DataFim)
                            and (hsspaga.cpagopaga = 'S' and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim +1)
                            and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                            and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                            and ((hsspaga.dparcpaga is null) or (hsspaga.dparcpaga > p_DataFim))
                            and ((hsspaga.cflagpaga <> 'P') or ((hsspaga.cflagpaga = 'P') and (hsspaga.dgerapaga < p_DataFim + 1)))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '3'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssadpr, hssusua
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpr.nnumea550r is null
                                           and hssadpr.nrefeusua = hssusua.nnumeusua
                                           and ((hsspaga.cpagopaga = 'N' and decode(p_cceconf,'8',dinicpaga,
                                                                                              '9',decode(ctprdadpr,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                                              '10',decode(ctprdadpr,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                                              trunc(dgerapaga)) < p_DataFim + 1 ) or
                                                (hsspaga.cpagopaga = 'S' and decode(p_cceconf,'8',dinicpaga,
                                                                                              '9',decode(ctprdadpr,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                                              '10',decode(ctprdadpr,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                                              trunc(dgerapaga)) < p_DataFim + 1 and
                                                 (decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) > p_DataFim or
                                                  decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim + 1 and
                                                  decode(p_cceconf,'8',dinicpaga,
                                                                   '9',decode(ctprdadpr,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                   '10',decode(ctprdadpr,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                   trunc(dgerapaga)) > p_DataFim))))
                            and decode(p_cceconf,'8',nvl(dinicpaga,dgerapaga),'9',dgerapaga,'10',dgerapaga) < p_DataFim + 1
                            and dgerapaga < p_DataFim + 1
                            and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga > p_DataFim))
                            and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga > p_DataFim))
                            and ((hsspaga.dparcpaga is null) or (hsspaga.dparcpaga > p_DataFim))
                            and ((hsspaga.cflagpaga <> 'P') or
                                ((hsspaga.cflagpaga = 'P') and (hsspaga.dgerapaga < p_DataFim + 1)))
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '4'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssadpr, hssusua
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpr.nnumea550r is null
                                           and hssadpr.nrefeusua = hssusua.nnumeusua)
                            and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) >= p_DataInicio
                            and decode(p_TipoPag,'C',hsspaga.dcredpaga,hsspaga.dpagapaga) < p_DataFim + 1
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '5'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssadpr, hssusua
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpr.nnumea550r is null
                                           and hssadpr.nrefeusua = hssusua.nnumeusua)
                            and decode(p_TipoPag,'V',dvencpaga,'G',dgerapaga,'P',dpagapaga,decode(p_cceconf,'8',dinicpaga,'9',trunc(dgerapaga),'10',trunc(dgerapaga))) >= p_DataInicio
                            and decode(p_TipoPag,'V',dvencpaga,'G',dgerapaga,'P',dpagapaga,decode(p_cceconf,'8',dinicpaga,'9',trunc(dgerapaga),'10',trunc(dgerapaga))) < p_DataFim + 1
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where (p_Quadro = '6' or p_Quadro = '10')
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssadpr, hssusua
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpr.nnumea550r is null
                                           and hssadpr.nrefeusua = hssusua.nnumeusua
                                           and decode(p_cceconf,'8',dinicpaga,
                                                                '9',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                '10',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                trunc(dgerapaga)) >= p_DataInicio
                                           and decode(p_cceconf,'8',dinicpaga,
                                                                '9',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                '10',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                trunc(dgerapaga)) < p_DataFim + 1
                                           and ((hsspaga.dcancpaga is null) or (hsspaga.dcancpaga >= decode(p_cceconf,'8',dinicpaga,
                                                                                                                      '9',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                                                                      '10',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                                                                      trunc(dgerapaga))))
                                           and ((hsspaga.dinatpaga is null) or (hsspaga.dinatpaga >= decode(p_cceconf,'8',dinicpaga,
                                                                                                                      '9',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                                                                      '10',decode(CTPRDADPR,'M',dinicpaga,'R',dinicpaga,trunc(dgerapaga)),
                                                                                                                      trunc(dgerapaga)))))
                            and hsspaga.cflagpaga <> 'P'
                            and hsspaga.corigpaga <> 'D'
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '8'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssadpr, hssusua
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpr.nnumea550r is null
                                           and hssadpr.nrefeusua = hssusua.nnumeusua)
                            and hsspaga.dcancpaga >= p_DataInicio
                            and hsspaga.dcancpaga < p_DataFim + 1
                         union all
                         select hsspaga.nnumepaga
                           from hsspaga
                          where p_Quadro = '9'
                            and ((hsspaga.nnumepaga = p_IdPaga) or (p_IdPaga is null))
                            and exists (select hssadpag.nnumepaga
                                          from hssadpag, hssadpr, hssusua
                                         where hssadpag.nnumepaga = hsspaga.nnumepaga
                                           and hssadpag.nnumeadpr = hssadpr.nnumeadpr
                                           and hssadpr.nnumea550r is null
                                           and hssadpr.nrefeusua = hssusua.nnumeusua)
                            and hsspaga.dinatpaga >= p_DataInicio
                            and hsspaga.dinatpaga < p_DataFim + 1) loop

      for reg in (select hsspaga.nnumepaga,  hsspaga.dcredpaga data_credito,       hsspaga.nvencpaga, hsspaga.nvmenpaga,
                         hsspaga.cflagpaga,  hsspaga.cpagopaga, hsspaga.ccomppaga, hsspaga.dcancpaga, hsspaga.dinatpaga, hsspaga.dparcpaga,
                         hsspaga.dpagapaga,  hsspaga.dvencpaga, hsspaga.ndocupaga, hsspaga.dgerapaga, hsspaga.ccintpaga, hsspaga.nutitusua,
                         hsspaga.dcredpaga,  hsspaga.dinicpaga, hsspaga.dfinapaga, hsspaga.nnumeusua, hsspaga.nnumesetor, hsspaga.nenvilopg,
                         hssadpr.nrefeusua id_usuario,
                         hsspaga.nnumeusua id_titular,
                         hssplan.nnumeplan, hssplan.clei_plan, hssplan.ccobeplan, hssplan.ccodiplan,
                         hssplan.cdescplan, hssplan.cmodaplan, hssplan.cans_plan,
                         nvl(nvaloadpag,0) valor,to_char(null) ctipoduspg,
                         decode(p_cceconf,'8',hsspaga.dinicpaga,
                                          '9',decode(hssadpr.ctprdadpr,'M',hsspaga.dinicpaga,'R',hsspaga.dinicpaga,trunc(hsspaga.dgerapaga)),
                                          '10',decode(hssadpr.ctprdadpr,'M',hsspaga.dinicpaga,'R',hsspaga.dinicpaga,trunc(hsspaga.dgerapaga)),
                                          trunc(hsspaga.dgerapaga)) data_inicial,
                         decode(p_cceconf,'8',hsspaga.dinicpaga,
                                          '9',decode(hssadpr.ctprdadpr,'M',hsspaga.dinicpaga,'R',hsspaga.dinicpaga,trunc(hsspaga.dgerapaga)),
                                          '10',decode(hssadpr.ctprdadpr,'M',hsspaga.dinicpaga,'R',hsspaga.dinicpaga,trunc(hsspaga.dgerapaga)),
                                          trunc(hsspaga.dgerapaga)) data_final,
                         hssadpag.norippaga id_original,
                         hsstitu.csitutitu,  hsstitu.dconttitu,  hsstitu.nnumetitu, hsstitu.dsitutitu,
                         hsstitu.nnumeconge, hsspaga.nnumeestab, hsstitu.nnumeempr, hsstitu.dvigetitu, hsstitu.cans_titu,
                         decode(nvl(hsstitu.cbenetitu,'1'),'1','B','2','B','3','C','5','5','6','F') cbenetitu, hsstitu.cbenetitu natureza_beneficiario, hsstitu.cnatutitu,
                         case when v_cconceitoplanocont = 'C' then
                                decode(hsstitu.nnumeempr,null,'PF',decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                              when v_cconceitoplanocont = 'P' then
                                decode(hsstitu.nnumeempr,null,decode(cnatutitu,'3','PJ','4','PJ','PF'),decode(hsspaga.nnumeusua,null,'PJ','PFF'))
                         end tipo_pessoa, ctprdadpr,
                         nvl(hssconge.cctb_conge,'S') cctb_conge,
                         hsslopg.nnumelopg, hsslopg.cctb_lopg,hsslopg.nnumecont,
                         decode(p_cceconf,'8',nvl(hsspaga.dinicpaga,hsspaga.dgerapaga),'9',hsspaga.dgerapaga,'10',hsspaga.dgerapaga) competencia_base,
                         decode(p_cceconf,'6',trunc(hsspaga.dgerapaga),
                                          '7',trunc(hsspaga.dgerapaga),
                                          '8',hsspaga.dinicpaga,
                                          '9',decode(hssadpr.ctprdadpr,'M',hsspaga.dinicpaga,'R',hsspaga.dinicpaga,trunc(hsspaga.dgerapaga)),
                                          '10',decode(hssadpr.ctprdadpr,'M',hsspaga.dinicpaga,'R',hsspaga.dinicpaga,trunc(hsspaga.dgerapaga)),
                                          trunc(hsspaga.dgerapaga)) competencia_base_rn314,
                         7 sequencia,decode(hssadpr.ctprdadpr,'1',to_number(null),'M',to_number(null),fineven.nnumeeven) id, nvl(cctb_even,'S') contabiliza, ' ' despesa, hssadpr.credeadpr rede, hssadpr.cdespadpr tipo_despesa,
                         NVL(fineven.cdesceven,'Acréscimos/descontos') descricao,'ADPAG' tipo_dado,
                         to_number(null) id_guia, to_number(null) id_conta, to_number(null) nnparpacon, to_date(null) data_conta, to_number(null) id_prestador,
                         hssadpag.nnumeadpr, 'A' ctrectxmen, fineven.cissreven base_iss_faturamento
                    from hsspaga, hssadpag, fineven, hssadpr, hsstitu, hssusua, hssplan, hssconge, hsslopg
                   where hsspaga.nnumepaga   = mensalidades.nnumepaga
                     and hsspaga.nnumepaga   = hssadpag.nnumepaga
                     and hsspaga.nnumelopg   = hsslopg.nnumelopg
                     and hsslopg.cctb_lopg   = 'S'
                     and hssadpag.nnumeeven  = fineven.nnumeeven(+)
                     and hssadpag.nnumeadpr  = hssadpr.nnumeadpr
                     and hssadpr.nrefeusua   = hssusua.nnumeusua
                     and hssadpr.nnumetitu   = hsstitu.nnumetitu
                     and hsstitu.nnumeconge  = hssconge.nnumeconge(+)
                     and hssusua.nnumeplan   = hssplan.nnumeplan
                     and hssadpr.nnumea550r is null) loop

        if reg.cctb_conge = 'S' then
          v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
          v_dados.SEQUENCIA              := reg.SEQUENCIA;
          v_dados.ID                     := reg.ID;
          if reg.ctprdadpr = '1' or reg.ctprdadpr = 'M' or reg.ctprdadpr = 'R' then
            v_dados.CONTABILIZA          := 'S';
          else
            v_dados.CONTABILIZA            := reg.CONTABILIZA;
          end if;
          v_dados.DESPESA                := reg.DESPESA;
          v_dados.REDE                   := reg.REDE;
          v_dados.TIPO_DESPESA           := reg.TIPO_DESPESA;
          v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
          v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
          v_dados.CCODIPLAN              := reg.CCODIPLAN;
          v_dados.CDESCPLAN              := reg.CDESCPLAN;
          v_dados.NNUMETITU              := reg.NNUMETITU;
          v_dados.TIPO_PESSOA            := reg.TIPO_PESSOA;
          v_dados.CBENETITU              := reg.CBENETITU;
          v_dados.NATUREZA_BENEFICIARIO  := reg.NATUREZA_BENEFICIARIO;
          v_dados.CNATUTITU              := reg.CNATUTITU;
          v_dados.CMODAPLAN              := reg.CMODAPLAN;
          v_dados.VALOR                  := reg.VALOR;
          v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
          v_dados.DATA_FINAL             := reg.DATA_FINAL;
          v_dados.DATA_CREDITO           := reg.DATA_CREDITO;
          v_dados.ID_USUARIO             := reg.ID_USUARIO;
          v_dados.ID_TITULAR             := reg.ID_TITULAR;
          v_dados.NUTITUSUA              := reg.NUTITUSUA;
          v_dados.ID_ORIGINAL            := reg.ID_ORIGINAL;
          v_dados.DESCRICAO              := reg.DESCRICAO;
          v_dados.TIPO_DADO              := reg.TIPO_DADO;
          v_dados.COMPETENCIA_BASE_RN314 := reg.COMPETENCIA_BASE_RN314;
          v_dados.ID_GUIA                := reg.ID_GUIA;
          v_dados.ID_CONTA               := reg.ID_CONTA;
          v_dados.NNPARPACON             := reg.NNPARPACON;
          v_dados.DATA_CONTA             := reg.DATA_CONTA;
          v_dados.ID_PRESTADOR           := reg.ID_PRESTADOR;
          v_dados.NNUMEADPR              := reg.NNUMEADPR;
          v_dados.CTRECTXMEN             := reg.CTRECTXMEN;
          v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
          v_dados.BASE_ISS_FATURAMENTO   := reg.BASE_ISS_FATURAMENTO;
          v_dados.CCTB_CONGE             := reg.CCTB_CONGE;
          v_dados.CCTB_LOPG              := reg.CCTB_LOPG;
          v_dados.NNUMECONT              := reg.NNUMECONT;
          v_dados.CFLAGPAGA              := reg.CFLAGPAGA;
          v_dados.CPAGOPAGA              := reg.CPAGOPAGA;
          v_dados.CCOMPPAGA              := reg.CCOMPPAGA;
          v_dados.CSITUTITU              := reg.CSITUTITU;
          v_dados.CANS_PLAN              := reg.CANS_PLAN;
          v_dados.CCINTPAGA              := reg.CCINTPAGA;
          v_dados.CTIPODUSPG             := reg.CTIPODUSPG;
          v_dados.DCANCPAGA              := reg.DCANCPAGA;
          v_dados.DINATPAGA              := reg.DINATPAGA;
          v_dados.DPARCPAGA              := reg.DPARCPAGA;
          v_dados.DGERAPAGA              := reg.DGERAPAGA;
          v_dados.DPAGAPAGA              := reg.DPAGAPAGA;
          v_dados.DVENCPAGA              := reg.DVENCPAGA;
          v_dados.DCONTTITU              := reg.DCONTTITU;
          v_dados.DCREDPAGA              := reg.DCREDPAGA;
          v_dados.DSITUTITU              := reg.DSITUTITU;
          v_dados.COMPETENCIA_BASE       := reg.COMPETENCIA_BASE;
          v_dados.DINICPAGA              := reg.DINICPAGA;
          v_dados.DFINAPAGA              := reg.DFINAPAGA;
          v_dados.DVIGETITU              := reg.DVIGETITU;
          v_dados.NNUMESETOR             := reg.NNUMESETOR;
          v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
          v_dados.NNUMELOPG              := reg.NNUMELOPG;
          v_dados.NNUMECONGE             := reg.NNUMECONGE;
          v_dados.NNUMEESTAB             := reg.NNUMEESTAB;
          v_dados.NENVILOPG              := reg.NENVILOPG;
          v_dados.NNUMEUSUA              := reg.NNUMEUSUA;
          v_dados.NNUMEEMPR              := reg.NNUMEEMPR;
          v_dados.NVENCPAGA              := reg.NVENCPAGA;
          v_dados.NVMENPAGA              := reg.NVMENPAGA;
          v_dados.CANS_TITU              := reg.CANS_TITU;
          v_dados.POOL_DE_RISCO          := FUN_CONTRATO_POOL_DE_RISCO(reg.NNUMETITU, reg.COMPETENCIA_BASE_RN314);
          pipe row (v_dados);
        end if;
      end loop;
    end loop;
  end Fun_Comp_Acres_Desc;

  function ctb_ce_composicao(p_DataInicio in Date , p_DataFim in Date, p_cceconf in varchar2, p_TipoPag in varchar2 default null, p_IdPaga in number default null, p_Quadro in varchar2 default null) return typ_tb_ctb_ce_composicao pipelined as

  v_dados  typ_ctb_ce_composicao;
  v_estab_temp         number;
  v_estab_temp2        number;
  v_cconceitoplanocont varchar2(1);
    cursor cr_nota (p_cr_idPaga in number) is
      select nnotanotaf, nnumeestab from hsscnota, hssnotaf
       where nnumepaga = p_cr_idPaga
         and hsscnota.nnumenotaf = hssnotaf.nnumenotaf
       order by nnotanotaf desc;

    cursor cr_dados_contrato (p_cr_idPaga in number, p_cr_cconceitoplanocont in varchar) is
      select nvl(hsssetor.nnumeestab,hsstitu.nnumeestab) nnumeestab,
             hsspaga.nnumetitu, hsspaga.nnumeusua,
             case when p_cr_cconceitoplanocont = 'C' then
               decode(hsstitu.nnumeempr,null,'PF',decode(hsspaga.nnumeusua,null,'PJ','PFF'))
             when p_cr_cconceitoplanocont = 'P' then
               decode(hsstitu.nnumeempr,null,decode(cnatutitu,'3','PJ','4','PJ','PF'),decode(hsspaga.nnumeusua,null,'PJ','PFF'))
             end tipo_pessoa
        from hsspaga,hsstitu,hsssetor
       where hsspaga.nnumepaga = p_cr_idPaga
         and hsspaga.nnumetitu = hsstitu.nnumetitu
         and hsspaga.nnumesetor = hsssetor.nnumesetor(+);

    cursor cr_situacao (p_cr_idPaga in number) is
      select nvl(csituusua,csitutitu) csitutitu, trunc(nvl(dsituusua,dsitutitu)) dsitutitu
        from hsspaga,hssusua,hsstitu
       where hsspaga.nnumepaga = p_cr_idPaga
         and hsspaga.nnumetitu = hsstitu.nnumetitu
         and hsspaga.nnumetitu = hssusua.nnumetitu(+)
         and hsspaga.nnumeusua = hssusua.nnumeusua(+);
  begin
    v_cconceitoplanocont  := nvl(parametro_string('CCONCEITO_PLANO_CONT'),'C');

    for reg in (select *
                  from table(PKG_REG_AUXILIARES.Fun_Comp_Mensalidade(p_DataInicio,p_DataFim,p_cceconf,p_TipoPag,p_IdPaga,p_Quadro)))  loop
          v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
          v_dados.SEQUENCIA              := reg.SEQUENCIA;
          v_dados.ID                     := reg.ID;
          v_dados.CONTABILIZA            := reg.CONTABILIZA;
          v_dados.DESPESA                := reg.DESPESA;
          v_dados.REDE                   := reg.REDE;
          v_dados.TIPO_DESPESA           := reg.TIPO_DESPESA;
          v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
          v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
          v_dados.CCODIPLAN              := reg.CCODIPLAN;
          v_dados.CDESCPLAN              := reg.CDESCPLAN;
          v_dados.NNUMETITU              := reg.NNUMETITU;
          v_dados.TIPO_PESSOA            := reg.TIPO_PESSOA;
          v_dados.CBENETITU              := reg.CBENETITU;
          v_dados.NATUREZA_BENEFICIARIO  := reg.NATUREZA_BENEFICIARIO;
          v_dados.CNATUTITU              := reg.CNATUTITU;
          v_dados.CMODAPLAN              := reg.CMODAPLAN;
          v_dados.VALOR                  := reg.VALOR;
          v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
          v_dados.DATA_FINAL             := reg.DATA_FINAL;
          v_dados.DATA_CREDITO           := reg.DATA_CREDITO;
          v_dados.ID_USUARIO             := reg.ID_USUARIO;
          v_dados.ID_TITULAR             := reg.ID_TITULAR;
          v_dados.NUTITUSUA              := reg.NUTITUSUA;
          v_dados.ID_ORIGINAL            := reg.ID_ORIGINAL;
          v_dados.DESCRICAO              := reg.DESCRICAO;
          v_dados.TIPO_DADO              := reg.TIPO_DADO;
          v_dados.COMPETENCIA_BASE_RN314 := reg.COMPETENCIA_BASE_RN314;
          v_dados.ID_GUIA                := reg.ID_GUIA;
          v_dados.ID_CONTA               := reg.ID_CONTA;
          v_dados.NNPARPACON             := reg.NNPARPACON;
          v_dados.DATA_CONTA             := reg.DATA_CONTA;
          v_dados.ID_PRESTADOR           := reg.ID_PRESTADOR;
          v_dados.NNUMEADPR              := reg.NNUMEADPR;
          v_dados.CTRECTXMEN             := reg.CTRECTXMEN;
          v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
          v_dados.BASE_ISS_FATURAMENTO   := reg.BASE_ISS_FATURAMENTO;
          v_dados.CCTB_CONGE             := reg.CCTB_CONGE;
          v_dados.CCTB_LOPG              := reg.CCTB_LOPG;
          v_dados.NNUMECONT              := reg.NNUMECONT;
          v_dados.CFLAGPAGA              := reg.CFLAGPAGA;
          v_dados.CPAGOPAGA              := reg.CPAGOPAGA;
          v_dados.CCOMPPAGA              := reg.CCOMPPAGA;
          v_dados.CSITUTITU              := reg.CSITUTITU;
          v_dados.CANS_PLAN              := reg.CANS_PLAN;
          v_dados.CCINTPAGA              := reg.CCINTPAGA;
          v_dados.CTIPODUSPG             := reg.CTIPODUSPG;
          v_dados.DCANCPAGA              := reg.DCANCPAGA;
          v_dados.DINATPAGA              := reg.DINATPAGA;
          v_dados.DPARCPAGA              := reg.DPARCPAGA;
          v_dados.DGERAPAGA              := reg.DGERAPAGA;
          v_dados.DPAGAPAGA              := reg.DPAGAPAGA;
          v_dados.DVENCPAGA              := reg.DVENCPAGA;
          v_dados.DCONTTITU              := reg.DCONTTITU;
          v_dados.DCREDPAGA              := reg.DCREDPAGA;
          v_dados.DSITUTITU              := reg.DSITUTITU;
          v_dados.COMPETENCIA_BASE       := reg.COMPETENCIA_BASE;
          v_dados.DINICPAGA              := reg.DINICPAGA;
          v_dados.DFINAPAGA              := reg.DFINAPAGA;
          v_dados.DVIGETITU              := reg.DVIGETITU;
          v_dados.NNUMESETOR             := reg.NNUMESETOR;
          v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
          v_dados.NNUMELOPG              := reg.NNUMELOPG;
          v_dados.NNUMECONGE             := reg.NNUMECONGE;
          v_dados.NNUMEESTAB             := reg.NNUMEESTAB;
          v_dados.NENVILOPG              := reg.NENVILOPG;
          v_dados.NNUMEUSUA              := reg.NNUMEUSUA;
          v_dados.NNUMEEMPR              := reg.NNUMEEMPR;
          v_dados.NVENCPAGA              := reg.NVENCPAGA;
          v_dados.NVMENPAGA              := reg.NVMENPAGA;
          v_dados.CANS_TITU              := reg.CANS_TITU;
          v_dados.NNOTANOTAF             := null;

    open cr_nota(reg.NNUMEPAGA);
    fetch cr_nota into v_dados.nnotanotaf, v_estab_temp;
    close cr_nota;

      open cr_dados_contrato(reg.NNUMEPAGA,v_cconceitoplanocont);
      fetch cr_dados_contrato into v_estab_temp2, v_dados.NNUMETITU_PAGA, v_dados.ID_USUARIO_PAGA, v_dados.TIPO_PESSOA_PAGA;
    close cr_dados_contrato;

      if (nvl(v_dados.NNUMEESTAB,0) = 0) and (nvl(v_estab_temp,0) <> 0) then
        v_dados.NNUMEESTAB := v_estab_temp;
      elsif nvl(v_dados.NNUMEESTAB,0) = 0 then
        v_dados.NNUMEESTAB := v_estab_temp2;
    end if;

      if reg.NNUMEUSUA > 0 then
        open cr_situacao(reg.nnumepaga);
        fetch cr_situacao into v_dados.CSITUTITU, v_dados.DSITUTITU;
      close cr_situacao;
    end if;

      select FUN_CONTRATO_POOL_DE_RISCO(reg.NNUMETITU,reg.COMPETENCIA_BASE_RN314) into v_dados.POOL_DE_RISCO from dual;

      pipe row (v_dados);
    end loop;

    --Não devo listar demais sequencias para o Quadro de PPCNG
    if ( (p_Quadro <> '1') or (p_Quadro is null) ) then
      for reg in (select *
                    from table(PKG_REG_AUXILIARES.Fun_Comp_Copart(p_DataInicio,p_DataFim,p_cceconf,p_TipoPag,p_IdPaga,p_Quadro))) loop

            v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
            v_dados.SEQUENCIA              := reg.SEQUENCIA;
            v_dados.ID                     := reg.ID;
            v_dados.CONTABILIZA            := reg.CONTABILIZA;
            v_dados.DESPESA                := reg.DESPESA;
            v_dados.REDE                   := reg.REDE;
            v_dados.TIPO_DESPESA           := reg.TIPO_DESPESA;
            v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
            v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
            v_dados.CCODIPLAN              := reg.CCODIPLAN;
            v_dados.CDESCPLAN              := reg.CDESCPLAN;
            v_dados.NNUMETITU              := reg.NNUMETITU;
            v_dados.TIPO_PESSOA            := reg.TIPO_PESSOA;
            v_dados.CBENETITU              := reg.CBENETITU;
            v_dados.NATUREZA_BENEFICIARIO  := reg.NATUREZA_BENEFICIARIO;
            v_dados.CNATUTITU              := reg.CNATUTITU;
            v_dados.CMODAPLAN              := reg.CMODAPLAN;
            v_dados.VALOR                  := reg.VALOR;
            v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
            v_dados.DATA_FINAL             := reg.DATA_FINAL;
            v_dados.DATA_CREDITO           := reg.DATA_CREDITO;
            v_dados.ID_USUARIO             := reg.ID_USUARIO;
            v_dados.ID_TITULAR             := reg.ID_TITULAR;
            v_dados.NUTITUSUA              := reg.NUTITUSUA;
            v_dados.ID_ORIGINAL            := reg.ID_ORIGINAL;
            v_dados.DESCRICAO              := reg.DESCRICAO;
            v_dados.TIPO_DADO              := reg.TIPO_DADO;
            v_dados.COMPETENCIA_BASE_RN314 := reg.COMPETENCIA_BASE_RN314;
            v_dados.ID_GUIA                := reg.ID_GUIA;
            v_dados.ID_CONTA               := reg.ID_CONTA;
            v_dados.NNPARPACON             := reg.NNPARPACON;
            v_dados.DATA_CONTA             := reg.DATA_CONTA;
            v_dados.ID_PRESTADOR           := reg.ID_PRESTADOR;
            v_dados.NNUMEADPR              := reg.NNUMEADPR;
            v_dados.CTRECTXMEN             := reg.CTRECTXMEN;
            v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
            v_dados.BASE_ISS_FATURAMENTO   := reg.BASE_ISS_FATURAMENTO;
            v_dados.CCTB_CONGE             := reg.CCTB_CONGE;
            v_dados.CCTB_LOPG              := reg.CCTB_LOPG;
            v_dados.NNUMECONT              := reg.NNUMECONT;
            v_dados.CFLAGPAGA              := reg.CFLAGPAGA;
            v_dados.CPAGOPAGA              := reg.CPAGOPAGA;
            v_dados.CCOMPPAGA              := reg.CCOMPPAGA;
            v_dados.CSITUTITU              := reg.CSITUTITU;
            v_dados.CANS_PLAN              := reg.CANS_PLAN;
            v_dados.CCINTPAGA              := reg.CCINTPAGA;
            v_dados.CTIPODUSPG             := reg.CTIPODUSPG;
            v_dados.DCANCPAGA              := reg.DCANCPAGA;
            v_dados.DINATPAGA              := reg.DINATPAGA;
            v_dados.DPARCPAGA              := reg.DPARCPAGA;
            v_dados.DGERAPAGA              := reg.DGERAPAGA;
            v_dados.DPAGAPAGA              := reg.DPAGAPAGA;
            v_dados.DVENCPAGA              := reg.DVENCPAGA;
            v_dados.DCONTTITU              := reg.DCONTTITU;
            v_dados.DCREDPAGA              := reg.DCREDPAGA;
            v_dados.DSITUTITU              := reg.DSITUTITU;
            v_dados.COMPETENCIA_BASE       := reg.COMPETENCIA_BASE;
            v_dados.DINICPAGA              := reg.DINICPAGA;
            v_dados.DFINAPAGA              := reg.DFINAPAGA;
            v_dados.DVIGETITU              := reg.DVIGETITU;
            v_dados.NNUMESETOR             := reg.NNUMESETOR;
            v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
            v_dados.NNUMELOPG              := reg.NNUMELOPG;
            v_dados.NNUMECONGE             := reg.NNUMECONGE;
            v_dados.NNUMEESTAB             := reg.NNUMEESTAB;
            v_dados.NENVILOPG              := reg.NENVILOPG;
            v_dados.NNUMEUSUA              := reg.NNUMEUSUA;
            v_dados.NNUMEEMPR              := reg.NNUMEEMPR;
            v_dados.NVENCPAGA              := reg.NVENCPAGA;
            v_dados.NVMENPAGA              := reg.NVMENPAGA;
            v_dados.CANS_TITU              := reg.CANS_TITU;
            v_dados.FORMA_PAGAMENTO        := reg.FORMA_PAGAMENTO;
            v_dados.NNOTANOTAF             := null;

        open cr_nota(reg.NNUMEPAGA);
        fetch cr_nota into v_dados.nnotanotaf, v_estab_temp;
        close cr_nota;

        open cr_dados_contrato(reg.NNUMEPAGA,v_cconceitoplanocont);
        fetch cr_dados_contrato into v_estab_temp2, v_dados.NNUMETITU_PAGA, v_dados.ID_USUARIO_PAGA, v_dados.TIPO_PESSOA_PAGA;
        close cr_dados_contrato;

        if (nvl(v_dados.NNUMEESTAB,0) = 0) and (nvl(v_estab_temp,0) <> 0) then
          v_dados.NNUMEESTAB := v_estab_temp;
        elsif nvl(v_dados.NNUMEESTAB,0) = 0 then
          v_dados.NNUMEESTAB := v_estab_temp2;
    end if;

        if reg.NNUMEUSUA > 0 then
          open cr_situacao(reg.nnumepaga);
          fetch cr_situacao into v_dados.CSITUTITU, v_dados.DSITUTITU;
          close cr_situacao;
        end if;

        select FUN_CONTRATO_POOL_DE_RISCO(reg.NNUMETITU,reg.COMPETENCIA_BASE_RN314) into v_dados.POOL_DE_RISCO from dual;

        pipe row (v_dados);
      end loop;

      for reg in (select *
                    from table(PKG_REG_AUXILIARES.Fun_Comp_Outras_Receitas(p_DataInicio,p_DataFim,p_cceconf,p_TipoPag,p_IdPaga,p_Quadro))) loop

            v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
            v_dados.SEQUENCIA              := reg.SEQUENCIA;
            v_dados.ID                     := reg.ID;
            v_dados.CONTABILIZA            := reg.CONTABILIZA;
            v_dados.DESPESA                := reg.DESPESA;
            v_dados.REDE                   := reg.REDE;
            v_dados.TIPO_DESPESA           := reg.TIPO_DESPESA;
            v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
            v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
            v_dados.CCODIPLAN              := reg.CCODIPLAN;
            v_dados.CDESCPLAN              := reg.CDESCPLAN;
            v_dados.NNUMETITU              := reg.NNUMETITU;
            v_dados.TIPO_PESSOA            := reg.TIPO_PESSOA;
            v_dados.CBENETITU              := reg.CBENETITU;
            v_dados.NATUREZA_BENEFICIARIO  := reg.NATUREZA_BENEFICIARIO;
            v_dados.CNATUTITU              := reg.CNATUTITU;
            v_dados.CMODAPLAN              := reg.CMODAPLAN;
            v_dados.VALOR                  := reg.VALOR;
            v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
            v_dados.DATA_FINAL             := reg.DATA_FINAL;
            v_dados.DATA_CREDITO           := reg.DATA_CREDITO;
            v_dados.ID_USUARIO             := reg.ID_USUARIO;
            v_dados.ID_TITULAR             := reg.ID_TITULAR;
            v_dados.NUTITUSUA              := reg.NUTITUSUA;
            v_dados.ID_ORIGINAL            := reg.ID_ORIGINAL;
            v_dados.DESCRICAO              := reg.DESCRICAO;
            v_dados.TIPO_DADO              := reg.TIPO_DADO;
            v_dados.COMPETENCIA_BASE_RN314 := reg.COMPETENCIA_BASE_RN314;
            v_dados.ID_GUIA                := reg.ID_GUIA;
            v_dados.ID_CONTA               := reg.ID_CONTA;
            v_dados.NNPARPACON             := reg.NNPARPACON;
            v_dados.DATA_CONTA             := reg.DATA_CONTA;
            v_dados.ID_PRESTADOR           := reg.ID_PRESTADOR;
            v_dados.NNUMEADPR              := reg.NNUMEADPR;
            v_dados.CTRECTXMEN             := reg.CTRECTXMEN;
            v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
            v_dados.BASE_ISS_FATURAMENTO   := reg.BASE_ISS_FATURAMENTO;
            v_dados.CCTB_CONGE             := reg.CCTB_CONGE;
            v_dados.CCTB_LOPG              := reg.CCTB_LOPG;
            v_dados.NNUMECONT              := reg.NNUMECONT;
            v_dados.CFLAGPAGA              := reg.CFLAGPAGA;
            v_dados.CPAGOPAGA              := reg.CPAGOPAGA;
            v_dados.CCOMPPAGA              := reg.CCOMPPAGA;
            v_dados.CSITUTITU              := reg.CSITUTITU;
            v_dados.CANS_PLAN              := reg.CANS_PLAN;
            v_dados.CCINTPAGA              := reg.CCINTPAGA;
            v_dados.CTIPODUSPG             := reg.CTIPODUSPG;
            v_dados.DCANCPAGA              := reg.DCANCPAGA;
            v_dados.DINATPAGA              := reg.DINATPAGA;
            v_dados.DPARCPAGA              := reg.DPARCPAGA;
            v_dados.DGERAPAGA              := reg.DGERAPAGA;
            v_dados.DPAGAPAGA              := reg.DPAGAPAGA;
            v_dados.DVENCPAGA              := reg.DVENCPAGA;
            v_dados.DCONTTITU              := reg.DCONTTITU;
            v_dados.DCREDPAGA              := reg.DCREDPAGA;
            v_dados.DSITUTITU              := reg.DSITUTITU;
            v_dados.COMPETENCIA_BASE       := reg.COMPETENCIA_BASE;
            v_dados.DINICPAGA              := reg.DINICPAGA;
            v_dados.DFINAPAGA              := reg.DFINAPAGA;
            v_dados.DVIGETITU              := reg.DVIGETITU;
            v_dados.NNUMESETOR             := reg.NNUMESETOR;
            v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
            v_dados.NNUMELOPG              := reg.NNUMELOPG;
            v_dados.NNUMECONGE             := reg.NNUMECONGE;
            v_dados.NNUMEESTAB             := reg.NNUMEESTAB;
            v_dados.NENVILOPG              := reg.NENVILOPG;
            v_dados.NNUMEUSUA              := reg.NNUMEUSUA;
            v_dados.NNUMEEMPR              := reg.NNUMEEMPR;
            v_dados.NVENCPAGA              := reg.NVENCPAGA;
            v_dados.NVMENPAGA              := reg.NVMENPAGA;
            v_dados.CANS_TITU              := reg.CANS_TITU;
            v_dados.NNOTANOTAF             := null;

        open cr_nota(reg.NNUMEPAGA);
        fetch cr_nota into v_dados.nnotanotaf, v_estab_temp;
        close cr_nota;

        open cr_dados_contrato(reg.NNUMEPAGA,v_cconceitoplanocont);
        fetch cr_dados_contrato into v_estab_temp2, v_dados.NNUMETITU_PAGA, v_dados.ID_USUARIO_PAGA, v_dados.TIPO_PESSOA_PAGA;
        close cr_dados_contrato;

        if (nvl(v_dados.NNUMEESTAB,0) = 0) and (nvl(v_estab_temp,0) <> 0) then
          v_dados.NNUMEESTAB := v_estab_temp;
        elsif nvl(v_dados.NNUMEESTAB,0) = 0 then
          v_dados.NNUMEESTAB := v_estab_temp2;
        end if;

        if reg.NNUMEUSUA > 0 then
          open cr_situacao(reg.nnumepaga);
          fetch cr_situacao into v_dados.CSITUTITU, v_dados.DSITUTITU;
          close cr_situacao;
        end if;

        select FUN_CONTRATO_POOL_DE_RISCO(reg.NNUMETITU,reg.COMPETENCIA_BASE_RN314) into v_dados.POOL_DE_RISCO from dual;

        pipe row (v_dados);
      end loop;

      for reg in (select *
                    from table(PKG_REG_AUXILIARES.Fun_Comp_Aditivo(p_DataInicio,p_DataFim,p_cceconf,p_TipoPag,p_IdPaga,p_Quadro))) loop

            v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
            v_dados.SEQUENCIA              := reg.SEQUENCIA;
            v_dados.ID                     := reg.ID;
            v_dados.CONTABILIZA            := reg.CONTABILIZA;
            v_dados.DESPESA                := reg.DESPESA;
            v_dados.REDE                   := reg.REDE;
            v_dados.TIPO_DESPESA           := reg.TIPO_DESPESA;
            v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
            v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
            v_dados.CCODIPLAN              := reg.CCODIPLAN;
            v_dados.CDESCPLAN              := reg.CDESCPLAN;
            v_dados.NNUMETITU              := reg.NNUMETITU;
            v_dados.TIPO_PESSOA            := reg.TIPO_PESSOA;
            v_dados.CBENETITU              := reg.CBENETITU;
            v_dados.NATUREZA_BENEFICIARIO  := reg.NATUREZA_BENEFICIARIO;
            v_dados.CNATUTITU              := reg.CNATUTITU;
            v_dados.CMODAPLAN              := reg.CMODAPLAN;
            v_dados.VALOR                  := reg.VALOR;
            v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
            v_dados.DATA_FINAL             := reg.DATA_FINAL;
            v_dados.DATA_CREDITO           := reg.DATA_CREDITO;
            v_dados.ID_USUARIO             := reg.ID_USUARIO;
            v_dados.ID_TITULAR             := reg.ID_TITULAR;
            v_dados.NUTITUSUA              := reg.NUTITUSUA;
            v_dados.ID_ORIGINAL            := reg.ID_ORIGINAL;
            v_dados.DESCRICAO              := reg.DESCRICAO;
            v_dados.TIPO_DADO              := reg.TIPO_DADO;
            v_dados.COMPETENCIA_BASE_RN314 := reg.COMPETENCIA_BASE_RN314;
            v_dados.ID_GUIA                := reg.ID_GUIA;
            v_dados.ID_CONTA               := reg.ID_CONTA;
            v_dados.NNPARPACON             := reg.NNPARPACON;
            v_dados.DATA_CONTA             := reg.DATA_CONTA;
            v_dados.ID_PRESTADOR           := reg.ID_PRESTADOR;
            v_dados.NNUMEADPR              := reg.NNUMEADPR;
            v_dados.CTRECTXMEN             := reg.CTRECTXMEN;
            v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
            v_dados.BASE_ISS_FATURAMENTO   := reg.BASE_ISS_FATURAMENTO;
            v_dados.CCTB_CONGE             := reg.CCTB_CONGE;
            v_dados.CCTB_LOPG              := reg.CCTB_LOPG;
            v_dados.NNUMECONT              := reg.NNUMECONT;
            v_dados.CFLAGPAGA              := reg.CFLAGPAGA;
            v_dados.CPAGOPAGA              := reg.CPAGOPAGA;
            v_dados.CCOMPPAGA              := reg.CCOMPPAGA;
            v_dados.CSITUTITU              := reg.CSITUTITU;
            v_dados.CANS_PLAN              := reg.CANS_PLAN;
            v_dados.CCINTPAGA              := reg.CCINTPAGA;
            v_dados.CTIPODUSPG             := reg.CTIPODUSPG;
            v_dados.DCANCPAGA              := reg.DCANCPAGA;
            v_dados.DINATPAGA              := reg.DINATPAGA;
            v_dados.DPARCPAGA              := reg.DPARCPAGA;
            v_dados.DGERAPAGA              := reg.DGERAPAGA;
            v_dados.DPAGAPAGA              := reg.DPAGAPAGA;
            v_dados.DVENCPAGA              := reg.DVENCPAGA;
            v_dados.DCONTTITU              := reg.DCONTTITU;
            v_dados.DCREDPAGA              := reg.DCREDPAGA;
            v_dados.DSITUTITU              := reg.DSITUTITU;
            v_dados.COMPETENCIA_BASE       := reg.COMPETENCIA_BASE;
            v_dados.DINICPAGA              := reg.DINICPAGA;
            v_dados.DFINAPAGA              := reg.DFINAPAGA;
            v_dados.DVIGETITU              := reg.DVIGETITU;
            v_dados.NNUMESETOR             := reg.NNUMESETOR;
            v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
            v_dados.NNUMELOPG              := reg.NNUMELOPG;
            v_dados.NNUMECONGE             := reg.NNUMECONGE;
            v_dados.NNUMEESTAB             := reg.NNUMEESTAB;
            v_dados.NENVILOPG              := reg.NENVILOPG;
            v_dados.NNUMEUSUA              := reg.NNUMEUSUA;
            v_dados.NNUMEEMPR              := reg.NNUMEEMPR;
            v_dados.NVENCPAGA              := reg.NVENCPAGA;
            v_dados.NVMENPAGA              := reg.NVMENPAGA;
            v_dados.CANS_TITU              := reg.CANS_TITU;
            v_dados.NNOTANOTAF             := null;

        open cr_nota(reg.NNUMEPAGA);
        fetch cr_nota into v_dados.nnotanotaf, v_estab_temp;
        close cr_nota;

        open cr_dados_contrato(reg.NNUMEPAGA,v_cconceitoplanocont);
        fetch cr_dados_contrato into v_estab_temp2, v_dados.NNUMETITU_PAGA, v_dados.ID_USUARIO_PAGA, v_dados.TIPO_PESSOA_PAGA;
        close cr_dados_contrato;

        if (nvl(v_dados.NNUMEESTAB,0) = 0) and (nvl(v_estab_temp,0) <> 0) then
          v_dados.NNUMEESTAB := v_estab_temp;
        elsif nvl(v_dados.NNUMEESTAB,0) = 0 then
          v_dados.NNUMEESTAB := v_estab_temp2;
        end if;

        if reg.NNUMEUSUA > 0 then
          open cr_situacao(reg.nnumepaga);
          fetch cr_situacao into v_dados.CSITUTITU, v_dados.DSITUTITU;
          close cr_situacao;
        end if;

        select FUN_CONTRATO_POOL_DE_RISCO(reg.NNUMETITU,reg.COMPETENCIA_BASE_RN314) into v_dados.POOL_DE_RISCO from dual;

        pipe row (v_dados);
      end loop;

      for reg in (select *
                    from table(PKG_REG_AUXILIARES.Fun_Comp_Acres_Desc(p_DataInicio,p_DataFim,p_cceconf,p_TipoPag,p_IdPaga,p_Quadro))) loop

            v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
            v_dados.SEQUENCIA              := reg.SEQUENCIA;
            v_dados.ID                     := reg.ID;
            v_dados.CONTABILIZA            := reg.CONTABILIZA;
            v_dados.DESPESA                := reg.DESPESA;
            v_dados.REDE                   := reg.REDE;
            v_dados.TIPO_DESPESA           := reg.TIPO_DESPESA;
            v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
            v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
            v_dados.CCODIPLAN              := reg.CCODIPLAN;
            v_dados.CDESCPLAN              := reg.CDESCPLAN;
            v_dados.NNUMETITU              := reg.NNUMETITU;
            v_dados.TIPO_PESSOA            := reg.TIPO_PESSOA;
            v_dados.CBENETITU              := reg.CBENETITU;
            v_dados.NATUREZA_BENEFICIARIO  := reg.NATUREZA_BENEFICIARIO;
            v_dados.CNATUTITU              := reg.CNATUTITU;
            v_dados.CMODAPLAN              := reg.CMODAPLAN;
            v_dados.VALOR                  := reg.VALOR;
            v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
            v_dados.DATA_FINAL             := reg.DATA_FINAL;
            v_dados.DATA_CREDITO           := reg.DATA_CREDITO;
            v_dados.ID_USUARIO             := reg.ID_USUARIO;
            v_dados.ID_TITULAR             := reg.ID_TITULAR;
            v_dados.NUTITUSUA              := reg.NUTITUSUA;
            v_dados.ID_ORIGINAL            := reg.ID_ORIGINAL;
            v_dados.DESCRICAO              := reg.DESCRICAO;
            v_dados.TIPO_DADO              := reg.TIPO_DADO;
            v_dados.COMPETENCIA_BASE_RN314 := reg.COMPETENCIA_BASE_RN314;
            v_dados.ID_GUIA                := reg.ID_GUIA;
            v_dados.ID_CONTA               := reg.ID_CONTA;
            v_dados.NNPARPACON             := reg.NNPARPACON;
            v_dados.DATA_CONTA             := reg.DATA_CONTA;
            v_dados.ID_PRESTADOR           := reg.ID_PRESTADOR;
            v_dados.NNUMEADPR              := reg.NNUMEADPR;
            v_dados.CTRECTXMEN             := reg.CTRECTXMEN;
            v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
            v_dados.BASE_ISS_FATURAMENTO   := reg.BASE_ISS_FATURAMENTO;
            v_dados.CCTB_CONGE             := reg.CCTB_CONGE;
            v_dados.CCTB_LOPG              := reg.CCTB_LOPG;
            v_dados.NNUMECONT              := reg.NNUMECONT;
            v_dados.CFLAGPAGA              := reg.CFLAGPAGA;
            v_dados.CPAGOPAGA              := reg.CPAGOPAGA;
            v_dados.CCOMPPAGA              := reg.CCOMPPAGA;
            v_dados.CSITUTITU              := reg.CSITUTITU;
            v_dados.CANS_PLAN              := reg.CANS_PLAN;
            v_dados.CCINTPAGA              := reg.CCINTPAGA;
            v_dados.CTIPODUSPG             := reg.CTIPODUSPG;
            v_dados.DCANCPAGA              := reg.DCANCPAGA;
            v_dados.DINATPAGA              := reg.DINATPAGA;
            v_dados.DPARCPAGA              := reg.DPARCPAGA;
            v_dados.DGERAPAGA              := reg.DGERAPAGA;
            v_dados.DPAGAPAGA              := reg.DPAGAPAGA;
            v_dados.DVENCPAGA              := reg.DVENCPAGA;
            v_dados.DCONTTITU              := reg.DCONTTITU;
            v_dados.DCREDPAGA              := reg.DCREDPAGA;
            v_dados.DSITUTITU              := reg.DSITUTITU;
            v_dados.COMPETENCIA_BASE       := reg.COMPETENCIA_BASE;
            v_dados.DINICPAGA              := reg.DINICPAGA;
            v_dados.DFINAPAGA              := reg.DFINAPAGA;
            v_dados.DVIGETITU              := reg.DVIGETITU;
            v_dados.NNUMESETOR             := reg.NNUMESETOR;
            v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
            v_dados.NNUMELOPG              := reg.NNUMELOPG;
            v_dados.NNUMECONGE             := reg.NNUMECONGE;
            v_dados.NNUMEESTAB             := reg.NNUMEESTAB;
            v_dados.NENVILOPG              := reg.NENVILOPG;
            v_dados.NNUMEUSUA              := reg.NNUMEUSUA;
            v_dados.NNUMEEMPR              := reg.NNUMEEMPR;
            v_dados.NVENCPAGA              := reg.NVENCPAGA;
            v_dados.NVMENPAGA              := reg.NVMENPAGA;
            v_dados.CANS_TITU              := reg.CANS_TITU;
            v_dados.NNOTANOTAF             := null;

        open cr_nota(reg.NNUMEPAGA);
        fetch cr_nota into v_dados.nnotanotaf, v_estab_temp;
        close cr_nota;

        open cr_dados_contrato(reg.NNUMEPAGA,v_cconceitoplanocont);
        fetch cr_dados_contrato into v_estab_temp2, v_dados.NNUMETITU_PAGA, v_dados.ID_USUARIO_PAGA, v_dados.TIPO_PESSOA_PAGA;
        close cr_dados_contrato;

        if (nvl(v_dados.NNUMEESTAB,0) = 0) and (nvl(v_estab_temp,0) <> 0) then
          v_dados.NNUMEESTAB := v_estab_temp;
        elsif nvl(v_dados.NNUMEESTAB,0) = 0 then
          v_dados.NNUMEESTAB := v_estab_temp2;
        end if;

        if reg.NNUMEUSUA > 0 then
          open cr_situacao(reg.nnumepaga);
          fetch cr_situacao into v_dados.CSITUTITU, v_dados.DSITUTITU;
          close cr_situacao;
        end if;

        select FUN_CONTRATO_POOL_DE_RISCO(reg.NNUMETITU,reg.COMPETENCIA_BASE_RN314) into v_dados.POOL_DE_RISCO from dual;

        pipe row (v_dados);
      end loop;
    end if;

  end ctb_ce_composicao;

  function Fun_Valor_Devolucao (p_IdPaga in number , p_IdUsuario in number, p_DataInicio in Date, p_TipoDuspg in varchar2, p_DataBase in Date, p_Quadro in number) return number as

  v_valordevolucao number;

  cursor cr_Devolucao_Fat is
  select nvl(sum(nvl(nvalodevpg,0)),0) nvalodevpg
    from findevpg, findocu
   where nnumepaga  = p_IdPaga
     and nnumeusua  = p_IdUsuario
     and dinicduspg = p_DataInicio
     and ctipoduspg = p_TipoDuspg
     and (demisdocu <= p_DataBase or crantdevpg = 'S')
     and findevpg.nnumedocu = findocu.nnumedocu;

  cursor cr_Devolucao_Rec is
  select nvl(sum(nvl(nvalodevpg,0)),0) nvalodevpg
    from findevpg, findocu
   where nnumepaga  = p_IdPaga
     and nnumeusua  = p_IdUsuario
     and dinicduspg = p_DataInicio
     and ctipoduspg = p_TipoDuspg
     and demisdocu <= p_DataBase
     and findevpg.nnumedocu = findocu.nnumedocu;
  begin
    if p_Quadro = 1 then
      open  cr_Devolucao_Fat;
      fetch cr_Devolucao_Fat into v_valordevolucao;
      close cr_Devolucao_Fat;
    elsif p_Quadro = 2 then
      open  cr_Devolucao_Rec;
      fetch cr_Devolucao_Rec into v_valordevolucao;
      close cr_Devolucao_Rec;
    end if;
    return nvl(v_valordevolucao,0);
  end Fun_Valor_Devolucao;

  procedure stp_IncrementaDados (p_Idpaga       in number,
                                 p_Idusua       in number,
                                 p_idEstab      in number,
                                 p_IdContrato   in number,
                                 p_CompRN314    in date,
                                 p_estab        out number,
                                 p_pessoa       out varchar2,
                                 p_Situacao     out varchar2,
                                 p_DataSituacao out date,
                                 p_poolRisco    out varchar2) as

  v_dados  typ_ctb_ce_composicao;
  v_estab_temp         number;
  v_estab_temp2        number;
  v_cconceitoplanocont varchar2(1);

    cursor cr_nota (p_cr_idPaga in number) is
      select nnotanotaf, nnumeestab
        from hsscnota, hssnotaf
       where nnumepaga = p_cr_idPaga
         and hsscnota.nnumenotaf = hssnotaf.nnumenotaf
       order by nnotanotaf desc;

    cursor cr_dados_contrato (p_cr_idPaga in number, p_cr_cconceitoplanocont in varchar) is
      select nvl(hsssetor.nnumeestab,hsstitu.nnumeestab) nnumeestab,
             case when p_cr_cconceitoplanocont = 'C' then
               decode(hsstitu.nnumeempr,null,'PF',decode(hsspaga.nnumeusua,null,'PJ','PFF'))
             when p_cr_cconceitoplanocont = 'P' then
               decode(hsstitu.nnumeempr,null,decode(cnatutitu,'3','PJ','4','PJ','PF'),decode(hsspaga.nnumeusua,null,'PJ','PFF'))
             end tipo_pessoa
        from hsspaga,hsstitu,hsssetor
       where hsspaga.nnumepaga = p_cr_idPaga
         and hsspaga.nnumetitu = hsstitu.nnumetitu
         and hsspaga.nnumesetor = hsssetor.nnumesetor(+);

    cursor cr_situacao (p_cr_idUsua in number) is
      select csituusua, trunc(dsituusua)
        from hssusua
       where hssusua.nnumeusua = p_cr_idUsua;

  begin
    v_cconceitoplanocont  := nvl(parametro_string('CCONCEITO_PLANO_CONT'),'C');

    open cr_nota(p_Idpaga);
    fetch cr_nota into v_dados.nnotanotaf, v_estab_temp;
    close cr_nota;

    open cr_dados_contrato(p_Idpaga,v_cconceitoplanocont);
    fetch cr_dados_contrato into v_estab_temp2,  p_pessoa;
    close cr_dados_contrato;

    if (nvl(p_idEstab,0) = 0) and (nvl(v_estab_temp,0) <> 0) then
      p_estab := v_estab_temp;
    elsif nvl(p_idEstab,0) = 0 then
      p_estab := v_estab_temp2;
    end if;

    if p_Idusua > 0 then
      open cr_situacao(p_Idusua);
      fetch cr_situacao into p_Situacao , p_DataSituacao;
      close cr_situacao;
    end if;

    select FUN_CONTRATO_POOL_DE_RISCO(p_IdContrato,p_CompRN314) into p_poolRisco from dual;
  end stp_IncrementaDados;

  function fun_retorna_ctb_ce_composicao (p_DataInicio in Date , p_DataFim in Date, p_cceconf in varchar2, p_TipoPag in varchar2 default null, p_IdPaga in number default null, p_Quadro in varchar2 default null, p_Tipo in varchar2 default 'A') return typ_tb_ctb_ce_composicao_imp pipelined as
    v_dados          typ_ctb_ce_composicao_imp;
    v_njurrplano     ctbconf.njurrplano%type;
    v_ndesrplano     ctbconf.ndesrplano%type;
    v_ndgloplano     ctbconf.ndgloplano%type;
    v_nirspplano     ctbconf.nirspplano%type;
    v_niss_plano     ctbconf.niss_plano%type;
    v_ninnfplano     ctbconf.ninnfplano%type;
    v_npis_plano     ctbconf.npis_plano%type;
    v_ncofiplano     ctbconf.ncofiplano%type;
    v_ncsllplano     ctbconf.ncsllplano%type;
    v_npermplano     ctbconf.npermplano%type;
    v_estab          number;
    v_pessoa         varchar2(3);
    v_Situacao       varchar2(1);
    v_DataSituacao   date;
    v_poolRisco      varchar2(1);

    cursor cr_configuracao is
      select njurrplano, ndesrplano, ndgloplano, nirspplano, niss_plano, ninnfplano, npis_plano, ncofiplano, ncsllplano, npermplano
        from ctbconf
       where nnumeaplan = (select max(nnumeaplan) from ctbaplan where dvigeaplan <= p_DataInicio);

  begin
    open cr_configuracao;
    fetch cr_configuracao into v_njurrplano, v_ndesrplano, v_ndgloplano, v_nirspplano, v_niss_plano, v_ninnfplano, v_npis_plano, v_ncofiplano, v_ncsllplano, v_npermplano;
    close cr_configuracao;

    if p_Quadro = '4' and p_tipo = 'A' then
      for reg in (SELECT TITULAR, DCONTTITU, DVIGETITU, DVENCPAGA, NDOCUPAGA, ORDEM, NNUMEPAGA, NNUMETITU, NNUMEUSUA, NNUMESETOR, DGERAPAGA, DATA_INICIAL, DATA_FINAL, CCODITITU, NNUMEPLAN,
                         MES, DCREDPAGA, DPAGAPAGA, PARTIDA, CONTRA_PARTIDA, ROUND(SUM(VALOR),2) VALOR, SUM(REC_MES_ANTERIOR) REC_MES_ANTERIOR,CMODAPLAN, CBENETITU,CNATUTITU,CCOBEPLAN,CLEI_PLAN,
                         NNUMEESTAB,COMPETENCIA_BASE_RN314,TIPO_PESSOA,TIPO_DESPESA, ID,CONTABILIZA,CCTB_CONGE,ID_USUARIO,ID_TITULAR,NUTITUSUA,
                         ID_ORIGINAL,REDE,DESCRICAO,TIPO_DADO,SEQUENCIA,DESPESA,ID_GUIA,ID_CONTA,NNPARPACON,DATA_CONTA,ID_PRESTADOR,NNUMEADPR,CTRECTXMEN,
                         CCTB_LOPG,NNUMECONT,CFLAGPAGA,CCOMPPAGA,CANS_PLAN,NNUMELOPG,NNUMECONGE,NENVILOPG,NNUMEEMPR,NVENCPAGA,NVMENPAGA,CANS_TITU,
                         DINATPAGA,DCANCPAGA,CCINTPAGA,DINICPAGA,DFINAPAGA,BASE_ISS_FATURAMENTO, CTIPODUSPG
                    FROM ( SELECT TITULAR, DCONTTITU, DVIGETITU, DVENCPAGA, NDOCUPAGA, ORDEM, NNUMEPAGA, NNUMETITU, NNUMEUSUA, NNUMESETOR, DGERAPAGA, DATA_INICIAL, DATA_FINAL, CCODITITU, NNUMEPLAN,
                                  MES, DCREDPAGA, DPAGAPAGA, (CASE WHEN VALOR < 0 THEN CONTRA_PARTIDA ELSE PARTIDA END) PARTIDA, (CASE WHEN VALOR < 0 THEN PARTIDA ELSE CONTRA_PARTIDA END) CONTRA_PARTIDA, VALOR, REC_MES_ANTERIOR REC_MES_ANTERIOR,CMODAPLAN, CBENETITU,CNATUTITU,CCOBEPLAN,CLEI_PLAN,
                                  NNUMEESTAB,COMPETENCIA_BASE_RN314,TIPO_PESSOA,TIPO_DESPESA, ID,CONTABILIZA,CCTB_CONGE,ID_USUARIO,ID_TITULAR,NUTITUSUA,
                                  ID_ORIGINAL,REDE,DESCRICAO,TIPO_DADO,SEQUENCIA,DESPESA,ID_GUIA,ID_CONTA,NNPARPACON,DATA_CONTA,ID_PRESTADOR,NNUMEADPR,CTRECTXMEN,
                                  CCTB_LOPG,NNUMECONT,CFLAGPAGA,CCOMPPAGA,CANS_PLAN,NNUMELOPG,NNUMECONGE,NENVILOPG,NNUMEEMPR,NVENCPAGA,NVMENPAGA,CANS_TITU,
                                  DINATPAGA,DCANCPAGA,CCINTPAGA,DINICPAGA,DFINAPAGA,BASE_ISS_FATURAMENTO, CTIPODUSPG
                             FROM (
                                   SELECT SUBSTR(NOME_TITULAR_BOLETO(CE.NNUMEPAGA),1,60) TITULAR, DCONTTITU, DVIGETITU, CE.DVENCPAGA, CE.NDOCUPAGA, 1 ORDEM, CE.NNUMEPAGA, CE.NNUMETITU, CE.NNUMEUSUA, CE.NNUMESETOR, CE.DGERAPAGA, DINICPAGA DATA_INICIAL, DFINAPAGA DATA_FINAL, SUBSTR(CODIGO_TITULAR_BOLETO(CE.NNUMEPAGA),1,16) CCODITITU, CE.NNUMEPLAN,CE.CMODAPLAN, CE.CBENETITU,CE.CNATUTITU,CE.CCOBEPLAN,CE.CLEI_PLAN,
                                          TO_CHAR(COMPETENCIA_BASE,'MM/YYYY') MES, DCREDPAGA, DPAGAPAGA,
                                          INTEGRA_CTB.RETORNA_PLANO_BANCO(CE.NNUMECONT,p_DataInicio) PARTIDA,
                                          INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                                       CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                                       CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,7,DECODE(ID,-3,1,CE.SEQUENCIA), CE.ID,CE.TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,SYSDATE,FORMA_PAGAMENTO,ID_CONTA) CONTRA_PARTIDA,
                                          VALOR, 0 REC_MES_ANTERIOR, CE.TIPO_PESSOA, NNUMECONGE, NNUMEEMPR, NENVILOPG,
                                          NNUMEESTAB,COMPETENCIA_BASE_RN314,TIPO_DESPESA,ID,CONTABILIZA,CCTB_CONGE,ID_USUARIO,ID_TITULAR,NUTITUSUA,
                                          ID_ORIGINAL,REDE,DESCRICAO,TIPO_DADO,SEQUENCIA,DESPESA,ID_GUIA,ID_CONTA,NNPARPACON,DATA_CONTA,ID_PRESTADOR,NNUMEADPR,CTRECTXMEN,
                                          CCTB_LOPG,NNUMECONT,CFLAGPAGA,CCOMPPAGA,CANS_PLAN,NNUMELOPG,NVENCPAGA,NVMENPAGA,CANS_TITU,
                                          DINATPAGA,DCANCPAGA,CCINTPAGA,DINICPAGA,DFINAPAGA,BASE_ISS_FATURAMENTO, CTIPODUSPG
                                     FROM TMP_CTB_CE_COMPOSICAO_Q15 CE
                                    WHERE DCREDPAGA BETWEEN p_DataInicio AND p_DataFim
                                      AND CONTABILIZA = 'S'
                                      AND VALOR <> 0
                                   UNION ALL
                                   SELECT TITULAR, DCONTTITU, DVIGETITU, CTB_CE.DVENCPAGA, CTB_CE.NDOCUPAGA, 2 ORDEM, CTB_CE.NNUMEPAGA, CTB_CE.NNUMETITU, CTB_CE.NNUMEUSUA, CTB_CE.NNUMESETOR, CTB_CE.DGERAPAGA, DINICPAGA DATA_INICIAL, DFINAPAGA DATA_FINAL, CCODITITU, CTB_CE.NNUMEPLAN,CTB_CE.CMODAPLAN,CTB_CE.CBENETITU,CTB_CE.CNATUTITU,CTB_CE.CCOBEPLAN,CTB_CE.CLEI_PLAN,
                                          TO_CHAR(COMPETENCIA_BASE,'MM/YYYY') MES, DCREDPAGA, DPAGAPAGA, INTEGRA_CTB.RETORNA_PLANO_BANCO(CTB_CE.NNUMECONT,p_DataInicio) PARTIDA,
                                          INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CBENETITU,CLEI_PLAN,CMODAPLAN,
                                                                                       CNATUTITU,CCOBEPLAN,NULL,
                                                                                       ' ',NNUMETITU,NNUMEPAGA,7,1, 0,TIPO_PESSOA,0,' ',DPAGAPAGA,DCREDPAGA,SYSDATE) CONTRA_PARTIDA,
                                          (NDESCNOTAF + NIR__NOTAF + NISSQNOTAF + NINSSNOTAF + NPIS_NOTAF + NCOFINOTAF + NCSLLNOTAF + NPERMNOTAF) * -1 TOTAL, 0 REC_MES_ANTERIOR, CTB_CE.TIPO_PESSOA, NNUMECONGE, NNUMEEMPR, NENVILOPG,
                                          NNUMEESTAB,COMPETENCIA_BASE, '' TIPO_DESPESA,TO_NUMBER(NULL) ID,'S' CONTABILIZA,CCTB_CONGE,TO_NUMBER(NULL) ID_USUARIO,TO_NUMBER(NULL) ID_TITULAR,NUTITUSUA,
                                          TO_NUMBER(NULL) ID_ORIGINAL, '' REDE, '' DESCRICAO,'' TIPO_DADO,TO_NUMBER(NULL) SEQUENCIA, '' DESPESA,TO_NUMBER(NULL) ID_GUIA,TO_NUMBER(NULL) ID_CONTA,TO_NUMBER(NULL) NNPARPACON,to_date(null,'DD/MM/YYYY') DATA_CONTA,TO_NUMBER(NULL) ID_PRESTADOR,TO_NUMBER(NULL) NNUMEADPR,'' CTRECTXMEN,
                                          CCTB_LOPG,NNUMECONT,CFLAGPAGA,CCOMPPAGA,CANS_PLAN,NNUMELOPG,NVENCPAGA,NVMENPAGA,CANS_TITU,
                                          DINATPAGA,DCANCPAGA,CCINTPAGA,DINICPAGA,DFINAPAGA,'' BASE_ISS_FATURAMENTO, '' CTIPODUSPG
                                     FROM CTB_CE
                                    WHERE DCREDPAGA BETWEEN p_DataInicio AND p_DataFim
                                      AND CCTB_CONGE = 'S'
                                      AND CCTB_LOPG = 'S'
                                      AND (p_cceconf NOT IN('8','9','10') OR NOT EXISTS (SELECT NNUMENOTAF FROM HSSIPAGA WHERE NNUMENOTAF = CTB_CE.NNUMENOTAF))
                                    UNION ALL
                                   -- Juros e multas
                                   SELECT TITULAR, DCONTTITU, DVIGETITU, CTB_CE.DVENCPAGA, CTB_CE.NDOCUPAGA, 3 ORDEM, CTB_CE.NNUMEPAGA, CTB_CE.NNUMETITU, CTB_CE.NNUMEUSUA, CTB_CE.NNUMESETOR, CTB_CE.DGERAPAGA, DINICPAGA DATA_INICIAL, DFINAPAGA DATA_FINAL, CCODITITU, CTB_CE.NNUMEPLAN,CTB_CE.CMODAPLAN,CTB_CE.CBENETITU,CTB_CE.CNATUTITU,CTB_CE.CCOBEPLAN,CTB_CE.CLEI_PLAN,
                                          TO_CHAR(COMPETENCIA_BASE,'MM/YYYY') MES, DCREDPAGA, DPAGAPAGA, INTEGRA_CTB.RETORNA_PLANO_BANCO(CTB_CE.NNUMECONT,p_DataInicio) PARTIDA, NVL(HSSPACRE.NNUMEPLANO,v_njurrplano) CONTRA_PARTIDA,
                                          NVL(NVL(NVALOPACRE,NVL(NJUROPAGA,0) + NVL(NMULTPAGA,0)),0) TOTAL, 0 REC_MES_ANTERIOR, CTB_CE.TIPO_PESSOA, NNUMECONGE, NNUMEEMPR, NENVILOPG,
                                          NNUMEESTAB,COMPETENCIA_BASE,'' TIPO_DESPESA,TO_NUMBER(NULL) ID,'S' CONTABILIZA,CCTB_CONGE,TO_NUMBER(NULL) ID_USUARIO,TO_NUMBER(NULL) ID_TITULAR,NUTITUSUA,
                                          TO_NUMBER(NULL) ID_ORIGINAL, '' REDE, '' DESCRICAO,'' TIPO_DADO,TO_NUMBER(NULL) SEQUENCIA, '' DESPESA,TO_NUMBER(NULL) ID_GUIA,TO_NUMBER(NULL) ID_CONTA,TO_NUMBER(NULL) NNPARPACON,to_date(null,'DD/MM/YYYY') DATA_CONTA,TO_NUMBER(NULL) ID_PRESTADOR,TO_NUMBER(NULL) NNUMEADPR,'' CTRECTXMEN,
                                          CCTB_LOPG,NNUMECONT,CFLAGPAGA,CCOMPPAGA,CANS_PLAN,NNUMELOPG,NVENCPAGA,NVMENPAGA,CANS_TITU,
                                          DINATPAGA,DCANCPAGA,CCINTPAGA,DINICPAGA,DFINAPAGA,'' BASE_ISS_FATURAMENTO, '' CTIPODUSPG
                                     FROM CTB_CE,HSSPACRE
                                    WHERE DCREDPAGA BETWEEN p_DataInicio AND p_DataFim
                                      AND CCTB_CONGE = 'S'
                                      AND CCTB_LOPG = 'S'
                                      AND NVL(NJUROPAGA,0) + NVL(NMULTPAGA,0) <> 0
                                      AND CTB_CE.NNUMEPAGA = HSSPACRE.NNUMEPAGA(+)
                                   UNION ALL
                                   -- Descontos
                                   SELECT TITULAR, DCONTTITU, DVIGETITU, CTB_CE.DVENCPAGA, CTB_CE.NDOCUPAGA, 4 ORDEM, CTB_CE.NNUMEPAGA, CTB_CE.NNUMETITU, CTB_CE.NNUMEUSUA, CTB_CE.NNUMESETOR, CTB_CE.DGERAPAGA, DINICPAGA DATA_INICIAL, DFINAPAGA DATA_FINAL, CCODITITU,CTB_CE.NNUMEPLAN,CTB_CE.CMODAPLAN,CTB_CE.CBENETITU,CTB_CE.CNATUTITU,CTB_CE.CCOBEPLAN,CTB_CE.CLEI_PLAN,
                                          TO_CHAR(COMPETENCIA_BASE,'MM/YYYY') MES, DCREDPAGA, DPAGAPAGA, INTEGRA_CTB.RETORNA_PLANO_BANCO(CTB_CE.NNUMECONT,p_DataInicio) PARTIDA, NVL(HSSPDESC.NNUMEPLANO,decode(CTB_CE.CRECMPAGA,'S',v_ndgloplano,v_ndesrplano)) CONTRA_PARTIDA,
                                          NVL(NVL(NVALOPDESC,NDESCPAGA),0) * (-1) TOTAL, 0 REC_MES_ANTERIOR,CTB_CE.TIPO_PESSOA, NNUMECONGE, NNUMEEMPR, NENVILOPG,
                                          NNUMEESTAB,COMPETENCIA_BASE,'' TIPO_DESPESA,TO_NUMBER(NULL) ID,'S' CONTABILIZA,CCTB_CONGE,TO_NUMBER(NULL) ID_USUARIO,TO_NUMBER(NULL) ID_TITULAR,NUTITUSUA,
                                          TO_NUMBER(NULL) ID_ORIGINAL, '' REDE, '' DESCRICAO,'' TIPO_DADO,TO_NUMBER(NULL) SEQUENCIA, '' DESPESA,TO_NUMBER(NULL) ID_GUIA,TO_NUMBER(NULL) ID_CONTA,TO_NUMBER(NULL) NNPARPACON,to_date(null,'DD/MM/YYYY') DATA_CONTA,TO_NUMBER(NULL) ID_PRESTADOR,TO_NUMBER(NULL) NNUMEADPR,'' CTRECTXMEN,
                                          CCTB_LOPG,NNUMECONT,CFLAGPAGA,CCOMPPAGA,CANS_PLAN,NNUMELOPG,NVENCPAGA,NVMENPAGA,CANS_TITU,
                                          DINATPAGA,DCANCPAGA,CCINTPAGA,DINICPAGA,DFINAPAGA,'' BASE_ISS_FATURAMENTO, '' CTIPODUSPG
                                     FROM CTB_CE,HSSPDESC
                                    WHERE DCREDPAGA BETWEEN p_DataInicio AND p_DataFim
                                      AND CCTB_CONGE = 'S'
                                      AND CCTB_LOPG = 'S'
                                      AND NVL(NDESCPAGA,0) <> 0
                                      AND CTB_CE.NNUMEPAGA = HSSPDESC.NNUMEPAGA(+)
                                   UNION ALL
                                   -- Rateio de Impostos HSSIPAGA
                                   SELECT SUBSTR(NOME_TITULAR_BOLETO(HSSPAGA.NNUMEPAGA),1,60),
                                          HSSTITU.DCONTTITU, HSSTITU.DVIGETITU, HSSPAGA.DVENCPAGA, HSSPAGA.NDOCUPAGA, 5 ORDEM,
                                          HSSIPAGA.NNUMEPAGA, HSSIPAGA.NNUMETITU, TO_NUMBER(NULL) NNUMEUSUA, TO_NUMBER(NULL) NNUMESETOR,
                                          HSSPAGA.DGERAPAGA, HSSPAGA.DINICPAGA DATA_INICIAL, HSSPAGA.DFINAPAGA DATA_FINAL, HSSTITU.CCODITITU, HSSTITU.NNUMEPLAN,CMODAIPAGA,CBENEIPAGA,CNATTIPAGA,CCOBEIPAGA,CLEI_IPAGA,
                                          TO_CHAR(HSSIPAGA.DDATAIPAGA,'MM/YYYY') MES, HSSPAGA.DCREDPAGA, HSSPAGA.DPAGAPAGA, INTEGRA_CTB.RETORNA_PLANO_BANCO(HSSLOPG.NNUMECONT,p_DataInicio) PARTIDA,
                                          INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(HSSIPAGA.CBENEIPAGA, HSSIPAGA.CLEI_IPAGA, HSSIPAGA.CMODAIPAGA, HSSIPAGA.CNATTIPAGA,
                                                                                       HSSIPAGA.CCOBEIPAGA,HSSIPAGA.CREDEIPAGA, HSSIPAGA.CTPDEIPAGA, HSSIPAGA.NNUMETITU,
                                                                                       HSSIPAGA.NNUMEPAGA,7,HSSIPAGA.NSEQUIPAGA, HSSIPAGA.NIDITIPAGA, HSSIPAGA.CTPESIPAGA,
                                                                                       HSSIPAGA.NVALOIPAGA,HSSIPAGA.CDESPIPAGA, HSSPAGA.DPAGAPAGA, HSSPAGA.DCREDPAGA) CONTRA_PARTIDA,
                                          HSSIPAGA.NVALOIPAGA * -1 TOTAL, 0 REC_MES_ANTERIOR, HSSIPAGA.CTPESIPAGA TIPO_PESSOA,
                                          HSSCONGE.NNUMECONGE, HSSTITU.NNUMEEMPR, HSSPAGA.NENVILOPG,
                                          NVL(HSSPAGA.NNUMEESTAB,HSSTITU.NNUMEESTAB),DDATAIPAGA,'' TIPO_DESPESA,TO_NUMBER(NULL) ID,'S' CONTABILIZA,CCTB_CONGE,TO_NUMBER(NULL) ID_USUARIO,TO_NUMBER(NULL) ID_TITULAR,NUTITUSUA,
                                          TO_NUMBER(NULL) ID_ORIGINAL, '' REDE, '' DESCRICAO,'' TIPO_DADO,TO_NUMBER(NULL) SEQUENCIA, '' DESPESA,TO_NUMBER(NULL) ID_GUIA,TO_NUMBER(NULL) ID_CONTA,TO_NUMBER(NULL) NNPARPACON,to_date(null,'DD/MM/YYYY') DATA_CONTA,TO_NUMBER(NULL) ID_PRESTADOR,TO_NUMBER(NULL) NNUMEADPR,'' CTRECTXMEN,
                                          CCTB_LOPG,HSSLOPG.NNUMECONT,CFLAGPAGA,CCOMPPAGA, (select envia_ans from table(pkg_plano.dados_plano(HSSTITU.NNUMEPLAN))) CANS_PLAN,HSSLOPG.NNUMELOPG,NVENCPAGA,NVMENPAGA,CANS_TITU,
                                          DINATPAGA,DCANCPAGA,CCINTPAGA,DINICPAGA,DFINAPAGA,'' BASE_ISS_FATURAMENTO, '' CTIPODUSPG
                                     FROM HSSIPAGA, HSSPAGA, HSSTITU, HSSCONGE, HSSLOPG
                                    WHERE HSSIPAGA.NNUMEPAGA = HSSPAGA.NNUMEPAGA
                                      AND HSSPAGA.NNUMETITU  = HSSTITU.NNUMETITU
                                      AND HSSTITU.NNUMECONGE = HSSCONGE.NNUMECONGE(+)
                                      AND HSSPAGA.NNUMELOPG  = HSSLOPG.NNUMELOPG
                                      AND HSSPAGA.DCREDPAGA BETWEEN p_DataInicio AND p_DataFim
                                      AND HSSCONGE.CCTB_CONGE = 'S'
                                      AND HSSLOPG.CCTB_LOPG = 'S'
                                      AND p_cceconf IN ('8','9','10')
                                    --Juros/Multa Embutidos
                                    UNION ALL
                                   SELECT SUBSTR(NOME_TITULAR_BOLETO(CE.NNUMEPAGA),1,60) TITULAR, DCONTTITU, DVIGETITU, CE.DVENCPAGA, CE.NDOCUPAGA, 1 ORDEM, CE.NNUMEPAGA, CE.NNUMETITU, CE.NNUMEUSUA, CE.NNUMESETOR, CE.DGERAPAGA, DINICPAGA DATA_INICIAL, DFINAPAGA DATA_FINAL, SUBSTR(CODIGO_TITULAR_BOLETO(CE.NNUMEPAGA),1,16) CCODITITU, CE.NNUMEPLAN,CE.CMODAPLAN, CE.CBENETITU,CE.CNATUTITU,CE.CCOBEPLAN,CE.CLEI_PLAN,
                                          TO_CHAR(COMPETENCIA_BASE,'MM/YYYY') MES, DCREDPAGA, DPAGAPAGA,
                                          INTEGRA_CTB.RETORNA_PLANO_BANCO(CE.NNUMECONT,p_DataInicio) PARTIDA,
                                          INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                                       CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                                       CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,2,13,-1,CE.TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,SYSDATE,FORMA_PAGAMENTO,ID_CONTA) CONTRA_PARTIDA,
                                          VALOR, 0 REC_MES_ANTERIOR, CE.TIPO_PESSOA, NNUMECONGE, NNUMEEMPR, NENVILOPG,
                                          NNUMEESTAB,COMPETENCIA_BASE_RN314,TIPO_DESPESA,ID,CONTABILIZA,CCTB_CONGE,ID_USUARIO,ID_TITULAR,NUTITUSUA,
                                          ID_ORIGINAL,REDE,DESCRICAO,TIPO_DADO,SEQUENCIA,DESPESA,ID_GUIA,ID_CONTA,NNPARPACON,DATA_CONTA,ID_PRESTADOR,NNUMEADPR,CTRECTXMEN,
                                          CCTB_LOPG,NNUMECONT,CFLAGPAGA,CCOMPPAGA,CANS_PLAN,NNUMELOPG,NVENCPAGA,NVMENPAGA,CANS_TITU,
                                          DINATPAGA,DCANCPAGA,CCINTPAGA,DINICPAGA,DFINAPAGA,BASE_ISS_FATURAMENTO, CTIPODUSPG
                                     FROM TMP_CTB_CE_COMPOSICAO_Q15 CE
                                    WHERE DCREDPAGA BETWEEN p_DataInicio AND p_DataFim
                                      AND SEQUENCIA = 13
                                      AND CONTABILIZA = 'S'
                                      AND VALOR <> 0
                                  )
                         )
                   WHERE VALOR <> 0
                  GROUP BY TITULAR, DCONTTITU, DVIGETITU, DVENCPAGA, NDOCUPAGA, ORDEM, NNUMEPAGA, NNUMETITU, NNUMEUSUA, NNUMESETOR, DGERAPAGA, DATA_INICIAL, DATA_FINAL, CCODITITU, NNUMEPLAN,
                         MES, DCREDPAGA, DPAGAPAGA, PARTIDA, CONTRA_PARTIDA,CMODAPLAN, CBENETITU,CNATUTITU,CCOBEPLAN,CLEI_PLAN,
                         NNUMEESTAB,COMPETENCIA_BASE_RN314,TIPO_PESSOA,TIPO_DESPESA, ID,CONTABILIZA,CCTB_CONGE,ID_USUARIO,ID_TITULAR,NUTITUSUA,
                         ID_ORIGINAL, REDE, DESCRICAO, TIPO_DADO,SEQUENCIA,DESPESA,ID_GUIA,ID_CONTA,NNPARPACON,DATA_CONTA,ID_PRESTADOR,NNUMEADPR,CTRECTXMEN,
                         CCTB_LOPG,NNUMECONT,CFLAGPAGA,CCOMPPAGA,CANS_PLAN,NNUMELOPG,NNUMECONGE,NENVILOPG,NNUMEEMPR,NVENCPAGA,NVMENPAGA,CANS_TITU,
                         DINATPAGA,DCANCPAGA,CCINTPAGA,DINICPAGA,DFINAPAGA,BASE_ISS_FATURAMENTO, CTIPODUSPG
                   ORDER BY 1,8,19,2,3,4
                )loop
        if reg.cctb_conge = 'S' then
          v_dados.TITULAR                := reg.TITULAR;
          v_dados.CCODITITU              := reg.CCODITITU;
          v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
          v_dados.SEQUENCIA              := reg.SEQUENCIA;
          v_dados.ID                     := reg.ID;
          v_dados.CONTABILIZA            := reg.CONTABILIZA;
          v_dados.DESPESA                := reg.DESPESA;
          v_dados.REDE                   := reg.REDE;
          v_dados.TIPO_DESPESA           := reg.TIPO_DESPESA;
          v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
          v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
          v_dados.CCODIPLAN              := retorna_codigo_plano(reg.NNUMEPLAN);
          v_dados.CDESCPLAN              := retorna_nome_plano(reg.NNUMEPLAN);
          v_dados.NNUMETITU              := reg.NNUMETITU;
          v_dados.TIPO_PESSOA            := reg.TIPO_PESSOA;
          v_dados.CBENETITU              := reg.CBENETITU;
          v_dados.NATUREZA_BENEFICIARIO  := reg.CBENETITU;
          v_dados.CNATUTITU              := reg.CNATUTITU;
          v_dados.CMODAPLAN              := reg.CMODAPLAN;
          v_dados.VALOR                  := reg.VALOR;
          v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
          v_dados.DATA_FINAL             := reg.DATA_FINAL;
          v_dados.DATA_CREDITO           := reg.DCREDPAGA;
          v_dados.ID_USUARIO             := reg.ID_USUARIO;
          v_dados.ID_TITULAR             := reg.ID_TITULAR;
          v_dados.NUTITUSUA              := reg.NUTITUSUA;
          v_dados.ID_ORIGINAL            := reg.ID_ORIGINAL;
          v_dados.DESCRICAO              := reg.DESCRICAO;
          v_dados.TIPO_DADO              := reg.TIPO_DADO;
          v_dados.COMPETENCIA_BASE_RN314 := reg.COMPETENCIA_BASE_RN314;
          v_dados.ID_GUIA                := reg.ID_GUIA;
          v_dados.ID_CONTA               := reg.ID_CONTA;
          v_dados.NNPARPACON             := reg.NNPARPACON;
          v_dados.DATA_CONTA             := reg.DATA_CONTA;
          v_dados.ID_PRESTADOR           := reg.ID_PRESTADOR;
          v_dados.NNUMEADPR              := reg.NNUMEADPR;
          v_dados.CTRECTXMEN             := reg.CTRECTXMEN;
          v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
          v_dados.BASE_ISS_FATURAMENTO   := reg.BASE_ISS_FATURAMENTO;
          v_dados.CCTB_CONGE             := reg.CCTB_CONGE;
          v_dados.CCTB_LOPG              := reg.CCTB_LOPG;
          v_dados.NNUMECONT              := reg.NNUMECONT;
          v_dados.CFLAGPAGA              := reg.CFLAGPAGA;
          v_dados.CPAGOPAGA              := 'S';
          v_dados.CCOMPPAGA              := reg.CCOMPPAGA;
          v_dados.CANS_PLAN              := reg.CANS_PLAN;
          v_dados.CCINTPAGA              := reg.CCINTPAGA;
          v_dados.CTIPODUSPG             := reg.CTIPODUSPG;
          v_dados.DCANCPAGA              := reg.DCANCPAGA;
          v_dados.DINATPAGA              := reg.DINATPAGA;
          v_dados.DPARCPAGA              := to_date(null,'DD/MM/YYYY');
          v_dados.DGERAPAGA              := reg.DGERAPAGA;
          v_dados.DPAGAPAGA              := reg.DPAGAPAGA;
          v_dados.DVENCPAGA              := reg.DVENCPAGA;
          v_dados.DCONTTITU              := reg.DCONTTITU;
          v_dados.DCREDPAGA              := reg.DCREDPAGA;
          v_dados.COMPETENCIA_BASE       := reg.COMPETENCIA_BASE_RN314;
          v_dados.DINICPAGA              := reg.DINICPAGA;
          v_dados.DFINAPAGA              := reg.DFINAPAGA;
          v_dados.DVIGETITU              := reg.DVIGETITU;
          v_dados.NNUMESETOR             := reg.NNUMESETOR;
          v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
          v_dados.NNUMELOPG              := reg.NNUMELOPG;
          v_dados.NNUMECONGE             := reg.NNUMECONGE;
          v_dados.NENVILOPG              := reg.NENVILOPG;
          v_dados.NNUMEUSUA              := reg.NNUMEUSUA;
          v_dados.NNUMEEMPR              := reg.NNUMEEMPR;
          v_dados.NVENCPAGA              := reg.NVENCPAGA;
          v_dados.NVMENPAGA              := reg.NVMENPAGA;
          v_dados.CANS_TITU              := reg.CANS_TITU;
          v_dados.NNOTANOTAF             := null;
          v_dados.NNUMETITU_PAGA         := reg.NNUMETITU;
          v_dados.ID_USUARIO_PAGA        := reg.NNUMEUSUA;

          stp_IncrementaDados(reg.NNUMEPAGA,reg.NNUMEUSUA,reg.NNUMEESTAB,reg.NNUMETITU,reg.COMPETENCIA_BASE_RN314,
                              v_estab, v_pessoa, v_Situacao, v_DataSituacao, v_poolRisco);

          v_dados.NNUMEESTAB       := nvl(v_estab,reg.NNUMEESTAB);
          v_dados.TIPO_PESSOA_PAGA := v_pessoa;
          v_dados.CSITUTITU        := nvl(v_Situacao,v_dados.CSITUTITU);
          v_dados.DSITUTITU        := nvl(v_DataSituacao,v_dados.DSITUTITU);
          v_dados.POOL_DE_RISCO    := v_poolRisco;

          v_dados.PARTIDA          := REG.PARTIDA;
          v_dados.CONTRA_PARTIDA   := REG.CONTRA_PARTIDA;
          v_dados.ORDEM            := REG.ORDEM;

          pipe row (v_dados);
        end if;
      end loop;
    elsif p_Quadro = '4' and p_tipo = 'S' then
      for reg in (SELECT TITULAR, DCONTTITU, DVIGETITU, DVENCPAGA, NDOCUPAGA, ORDEM, NNUMEPAGA, NNUMETITU, NNUMEUSUA, NNUMESETOR, DGERAPAGA, DINICPAGA, DFINAPAGA, CCODITITU, NNUMEPLAN,
                         MES, DCREDPAGA, DPAGAPAGA, PARTIDA, CONTRA_PARTIDA, ROUND(SUM(VALOR),2) VALOR, CMODAPLAN, CBENETITU, CNATUTITU, CCOBEPLAN, CLEI_PLAN, CCTB_CONGE,NNUMELOPG,
                         ROUND(SUM(VALOR_MES_ANT),2) VALOR_MES_ANT, ROUND(SUM(VALOR_MES),2) VALOR_MES, ROUND(SUM(VALOR_MES_PROX),2) VALOR_MES_PROX
                    FROM ( SELECT TITULAR, DCONTTITU, DVIGETITU, DVENCPAGA, NDOCUPAGA, ORDEM, NNUMEPAGA, NNUMETITU, NNUMEUSUA, NNUMESETOR, DGERAPAGA, DINICPAGA, DFINAPAGA, CCODITITU, NNUMEPLAN,
                                  MES, DCREDPAGA, DPAGAPAGA, (CASE WHEN VALOR < 0 THEN CONTRA_PARTIDA ELSE PARTIDA END) PARTIDA, (CASE WHEN VALOR < 0 THEN PARTIDA ELSE CONTRA_PARTIDA END) CONTRA_PARTIDA, VALOR, CMODAPLAN, CBENETITU,CNATUTITU,CCOBEPLAN,CLEI_PLAN, CCTB_CONGE,NNUMELOPG,
                                  VALOR_MES_ANT, VALOR_MES, VALOR_MES_PROX
                             FROM (
                                   SELECT SUBSTR(NOME_TITULAR_BOLETO(CE.NNUMEPAGA),1,60) TITULAR, DCONTTITU, DVIGETITU, CE.DVENCPAGA, CE.NDOCUPAGA, 1 ORDEM, CE.NNUMEPAGA, CE.NNUMETITU, CE.NNUMEUSUA, CE.NNUMESETOR, CE.DGERAPAGA, DINICPAGA, DFINAPAGA, SUBSTR(CODIGO_TITULAR_BOLETO(CE.NNUMEPAGA),1,16) CCODITITU, CE.NNUMEPLAN,CE.CMODAPLAN, CE.CBENETITU,CE.CNATUTITU,CE.CCOBEPLAN,CE.CLEI_PLAN,
                                          TO_CHAR(COMPETENCIA_BASE,'MM/YYYY') MES, DCREDPAGA, DPAGAPAGA,
                                          INTEGRA_CTB.RETORNA_PLANO_BANCO(CE.NNUMECONT,p_DataInicio) PARTIDA,
                                          INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                                       CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                                       CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,7,DECODE(ID,-3,1,CE.SEQUENCIA), CE.ID,CE.TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,SYSDATE,FORMA_PAGAMENTO,ID_CONTA) CONTRA_PARTIDA,
                                          VALOR, CE.TIPO_PESSOA, NNUMECONGE, NNUMEEMPR, NENVILOPG, CCTB_CONGE,NNUMELOPG,
                                          CASE WHEN DATA_INICIAL <  nvl(DINICPAGA, DVENCPAGA)                                         THEN VALOR ELSE 0 END VALOR_MES_ANT,
                                          CASE WHEN DATA_INICIAL >= nvl(DINICPAGA, DVENCPAGA) AND DATA_INICIAL <= Last_Day(DINICPAGA) THEN VALOR ELSE 0 END VALOR_MES,
                                          CASE WHEN DATA_INICIAL > Last_Day(DINICPAGA)                                                THEN VALOR ELSE 0 END VALOR_MES_PROX
                                     FROM TMP_CTB_CE_COMPOSICAO_Q15 CE
                                    WHERE DCREDPAGA BETWEEN p_DataInicio AND p_DataFim
                                      AND VALOR <> 0
                                      AND CONTABILIZA = 'S'
                                   UNION ALL
                                   SELECT TITULAR, DCONTTITU, DVIGETITU, CTB_CE.DVENCPAGA, CTB_CE.NDOCUPAGA, 2 ORDEM, CTB_CE.NNUMEPAGA, CTB_CE.NNUMETITU, CTB_CE.NNUMEUSUA, CTB_CE.NNUMESETOR, CTB_CE.DGERAPAGA, DINICPAGA, DFINAPAGA, CCODITITU, CTB_CE.NNUMEPLAN,CTB_CE.CMODAPLAN,CTB_CE.CBENETITU,CTB_CE.CNATUTITU,CTB_CE.CCOBEPLAN,CTB_CE.CLEI_PLAN,
                                          TO_CHAR(COMPETENCIA_BASE,'MM/YYYY') MES, DCREDPAGA, DPAGAPAGA, INTEGRA_CTB.RETORNA_PLANO_BANCO(CTB_CE.NNUMECONT,p_DataInicio) PARTIDA,
                                          INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CBENETITU,CLEI_PLAN,CMODAPLAN,
                                                                                       CNATUTITU,CCOBEPLAN,NULL,
                                                                                       ' ',NNUMETITU,NNUMEPAGA,7,1, 0,TIPO_PESSOA,0,' ',DPAGAPAGA,DCREDPAGA,SYSDATE) CONTRA_PARTIDA,
                                          (NDESCNOTAF + NIR__NOTAF + NISSQNOTAF + NINSSNOTAF + NPIS_NOTAF + NCOFINOTAF + NCSLLNOTAF + NPERMNOTAF) * -1 TOTAL, CTB_CE.TIPO_PESSOA, NNUMECONGE, NNUMEEMPR, NENVILOPG, CCTB_CONGE,NNUMELOPG,
                                          0 VALOR_MES_ANT,
                                          0 VALOR_MES,
                                          0 VALOR_MES_PROX
                                     FROM CTB_CE
                                    WHERE DCREDPAGA BETWEEN p_DataInicio AND p_DataFim
                                      AND CCTB_CONGE = 'S'
                                      AND CCTB_LOPG = 'S'
                                      AND (p_cceconf NOT IN('8','9','10') OR NOT EXISTS (SELECT NNUMENOTAF FROM HSSIPAGA WHERE NNUMENOTAF = CTB_CE.NNUMENOTAF))
                                    UNION ALL
                                   -- Juros e multas
                                   SELECT TITULAR, DCONTTITU, DVIGETITU, CTB_CE.DVENCPAGA, CTB_CE.NDOCUPAGA, 3 ORDEM, CTB_CE.NNUMEPAGA, CTB_CE.NNUMETITU, CTB_CE.NNUMEUSUA, CTB_CE.NNUMESETOR, CTB_CE.DGERAPAGA, DINICPAGA, DFINAPAGA, CCODITITU, CTB_CE.NNUMEPLAN,CTB_CE.CMODAPLAN,CTB_CE.CBENETITU,CTB_CE.CNATUTITU,CTB_CE.CCOBEPLAN,CTB_CE.CLEI_PLAN,
                                          TO_CHAR(COMPETENCIA_BASE,'MM/YYYY') MES, DCREDPAGA, DPAGAPAGA, INTEGRA_CTB.RETORNA_PLANO_BANCO(CTB_CE.NNUMECONT,p_DataInicio) PARTIDA, NVL(HSSPACRE.NNUMEPLANO,v_njurrplano) CONTRA_PARTIDA,
                                          NVL(NVL(NVALOPACRE,NVL(NJUROPAGA,0) + NVL(NMULTPAGA,0)),0) TOTAL, CTB_CE.TIPO_PESSOA, NNUMECONGE, NNUMEEMPR, NENVILOPG, CCTB_CONGE,NNUMELOPG,
                                          0 VALOR_MES_ANT,
                                          0 VALOR_MES,
                                          0 VALOR_MES_PROX
                                     FROM CTB_CE,HSSPACRE
                                    WHERE DCREDPAGA BETWEEN p_DataInicio AND p_DataFim
                                      AND CCTB_CONGE = 'S'
                                      AND CCTB_LOPG = 'S'
                                      AND NVL(NJUROPAGA,0) + NVL(NMULTPAGA,0) <> 0
                                      AND CTB_CE.NNUMEPAGA = HSSPACRE.NNUMEPAGA(+)
                                   UNION ALL
                                   -- Descontos
                                   SELECT TITULAR, DCONTTITU, DVIGETITU, CTB_CE.DVENCPAGA, CTB_CE.NDOCUPAGA, 4 ORDEM, CTB_CE.NNUMEPAGA, CTB_CE.NNUMETITU, CTB_CE.NNUMEUSUA, CTB_CE.NNUMESETOR, CTB_CE.DGERAPAGA, DINICPAGA, DFINAPAGA, CCODITITU,CTB_CE.NNUMEPLAN,CTB_CE.CMODAPLAN,CTB_CE.CBENETITU,CTB_CE.CNATUTITU,CTB_CE.CCOBEPLAN,CTB_CE.CLEI_PLAN,
                                          TO_CHAR(COMPETENCIA_BASE,'MM/YYYY') MES, DCREDPAGA, DPAGAPAGA, INTEGRA_CTB.RETORNA_PLANO_BANCO(CTB_CE.NNUMECONT,p_DataInicio) PARTIDA, NVL(HSSPDESC.NNUMEPLANO,decode(CTB_CE.CRECMPAGA,'S',v_ndgloplano,v_ndesrplano)) CONTRA_PARTIDA,
                                          NVL(NVL(NVALOPDESC,NDESCPAGA),0) * (-1) TOTAL, CTB_CE.TIPO_PESSOA, NNUMECONGE, NNUMEEMPR, NENVILOPG, CCTB_CONGE,NNUMELOPG,
                                          0 VALOR_MES_ANT,
                                          0 VALOR_MES,
                                          0 VALOR_MES_PROX
                                     FROM CTB_CE,HSSPDESC
                                    WHERE DCREDPAGA BETWEEN p_DataInicio AND p_DataFim
                                      AND CCTB_CONGE = 'S'
                                      AND CCTB_LOPG = 'S'
                                      AND NVL(NDESCPAGA,0) <> 0
                                      AND CTB_CE.NNUMEPAGA = HSSPDESC.NNUMEPAGA(+)
                                   UNION ALL
                                   -- Rateio de Impostos HSSIPAGA
                                   SELECT SUBSTR(NOME_TITULAR_BOLETO(HSSPAGA.NNUMEPAGA),1,60),
                                          HSSTITU.DCONTTITU, HSSTITU.DVIGETITU, HSSPAGA.DVENCPAGA, HSSPAGA.NDOCUPAGA, 5 ORDEM,
                                          HSSIPAGA.NNUMEPAGA, HSSIPAGA.NNUMETITU, TO_NUMBER(NULL) NNUMEUSUA, TO_NUMBER(NULL) NNUMESETOR,
                                          HSSPAGA.DGERAPAGA, HSSPAGA.DINICPAGA, HSSPAGA.DFINAPAGA, HSSTITU.CCODITITU, HSSTITU.NNUMEPLAN,CMODAIPAGA,CBENEIPAGA,CNATTIPAGA,CCOBEIPAGA,CLEI_IPAGA,
                                          TO_CHAR(HSSIPAGA.DDATAIPAGA,'MM/YYYY') MES, HSSPAGA.DCREDPAGA, HSSPAGA.DPAGAPAGA, INTEGRA_CTB.RETORNA_PLANO_BANCO(HSSLOPG.NNUMECONT,p_DataInicio) PARTIDA,
                                          INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(HSSIPAGA.CBENEIPAGA, HSSIPAGA.CLEI_IPAGA, HSSIPAGA.CMODAIPAGA, HSSIPAGA.CNATTIPAGA,
                                                                                       HSSIPAGA.CCOBEIPAGA,HSSIPAGA.CREDEIPAGA, HSSIPAGA.CTPDEIPAGA, HSSIPAGA.NNUMETITU,
                                                                                       HSSIPAGA.NNUMEPAGA,7,HSSIPAGA.NSEQUIPAGA, HSSIPAGA.NIDITIPAGA, HSSIPAGA.CTPESIPAGA,
                                                                                       HSSIPAGA.NVALOIPAGA,HSSIPAGA.CDESPIPAGA, HSSPAGA.DPAGAPAGA, HSSPAGA.DCREDPAGA) CONTRA_PARTIDA,
                                          HSSIPAGA.NVALOIPAGA * -1 TOTAL, HSSIPAGA.CTPESIPAGA TIPO_PESSOA,
                                          HSSCONGE.NNUMECONGE, HSSTITU.NNUMEEMPR, HSSPAGA.NENVILOPG, CCTB_CONGE,HSSPAGA.NNUMELOPG,
                                          0 VALOR_MES_ANT,
                                          0 VALOR_MES,
                                          0 VALOR_MES_PROX
                                     FROM HSSIPAGA, HSSPAGA, HSSTITU, HSSCONGE, HSSLOPG
                                    WHERE HSSIPAGA.NNUMEPAGA = HSSPAGA.NNUMEPAGA
                                      AND HSSPAGA.NNUMETITU  = HSSTITU.NNUMETITU
                                      AND HSSTITU.NNUMECONGE = HSSCONGE.NNUMECONGE(+)
                                      AND HSSPAGA.NNUMELOPG  = HSSLOPG.NNUMELOPG
                                      AND HSSPAGA.DCREDPAGA BETWEEN p_DataInicio AND p_DataFim
                                      AND HSSCONGE.CCTB_CONGE = 'S'
                                      AND HSSLOPG.CCTB_LOPG = 'S'
                                      AND p_cceconf IN ('8','9','10')
                                    -- Juros/Multa embutidos
                                    UNION ALL
                                   SELECT SUBSTR(NOME_TITULAR_BOLETO(CE.NNUMEPAGA),1,60) TITULAR, DCONTTITU, DVIGETITU, CE.DVENCPAGA, CE.NDOCUPAGA, 1 ORDEM, CE.NNUMEPAGA, CE.NNUMETITU, CE.NNUMEUSUA, CE.NNUMESETOR, CE.DGERAPAGA, DINICPAGA, DFINAPAGA, SUBSTR(CODIGO_TITULAR_BOLETO(CE.NNUMEPAGA),1,16) CCODITITU, CE.NNUMEPLAN,CE.CMODAPLAN, CE.CBENETITU,CE.CNATUTITU,CE.CCOBEPLAN,CE.CLEI_PLAN,
                                         TO_CHAR(COMPETENCIA_BASE,'MM/YYYY') MES, DCREDPAGA, DPAGAPAGA,
                                         INTEGRA_CTB.RETORNA_PLANO_BANCO(CE.NNUMECONT,p_DataInicio) PARTIDA,
                                         INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                                      CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                                      CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,2,13,-1,CE.TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,SYSDATE,FORMA_PAGAMENTO,ID_CONTA) CONTRA_PARTIDA,
                                         VALOR, CE.TIPO_PESSOA, NNUMECONGE, NNUMEEMPR, NENVILOPG, CCTB_CONGE,NNUMELOPG,
                                         CASE WHEN DATA_INICIAL <  nvl(DINICPAGA, DVENCPAGA)                                         THEN VALOR ELSE 0 END VALOR_MES_ANT,
                                         CASE WHEN DATA_INICIAL >= nvl(DINICPAGA, DVENCPAGA) AND DATA_INICIAL <= Last_Day(DINICPAGA) THEN VALOR ELSE 0 END VALOR_MES,
                                         CASE WHEN DATA_INICIAL > Last_Day(DINICPAGA)                                                THEN VALOR ELSE 0 END VALOR_MES_PROX
                                    FROM TMP_CTB_CE_COMPOSICAO_Q15 CE
                                   WHERE DCREDPAGA BETWEEN p_DataInicio AND p_DataFim
                                     AND SEQUENCIA = 13
                                     AND VALOR <> 0
                                     AND CONTABILIZA = 'S'
                                  )
                         )
                   WHERE VALOR <> 0
                  GROUP BY TITULAR, DCONTTITU, DVIGETITU, DVENCPAGA, NDOCUPAGA, ORDEM, NNUMEPAGA, NNUMETITU, NNUMEUSUA, NNUMESETOR, DGERAPAGA, DINICPAGA, DFINAPAGA, CCODITITU, NNUMEPLAN,
                           MES, DCREDPAGA, DPAGAPAGA, PARTIDA, CONTRA_PARTIDA,CMODAPLAN, CBENETITU, CNATUTITU, CCOBEPLAN, CLEI_PLAN, CCTB_CONGE,NNUMELOPG
                   ORDER BY 1,8,19,2,3,4
                )loop

        if reg.cctb_conge = 'S' then
          v_dados.TITULAR        := reg.TITULAR;
          v_dados.DCONTTITU      := reg.DCONTTITU;
          v_dados.DVIGETITU      := reg.DVIGETITU;
          v_dados.DVENCPAGA      := reg.DVENCPAGA;
          v_dados.NDOCUPAGA      := reg.NDOCUPAGA;
          v_dados.NNUMEPAGA      := reg.NNUMEPAGA;
          v_dados.NNUMETITU      := reg.NNUMETITU;
          v_dados.NNUMEUSUA      := reg.NNUMEUSUA;
          v_dados.NNUMESETOR     := reg.NNUMESETOR;
          v_dados.DGERAPAGA      := reg.DGERAPAGA;
          v_dados.DATA_INICIAL   := reg.DINICPAGA;
          v_dados.DATA_FINAL     := reg.DFINAPAGA;
          v_dados.CCODITITU      := reg.CCODITITU;
          v_dados.NNUMEPLAN      := reg.NNUMEPLAN;
          v_dados.CCOMPPAGA      := reg.MES;
          v_dados.DCREDPAGA      := reg.DCREDPAGA;
          v_dados.DPAGAPAGA      := reg.DPAGAPAGA;
          v_dados.PARTIDA        := reg.PARTIDA;
          v_dados.CONTRA_PARTIDA := reg.CONTRA_PARTIDA;
          v_dados.VALOR          := reg.VALOR;
          v_dados.CMODAPLAN      := reg.CMODAPLAN;
          v_dados.CBENETITU      := reg.CBENETITU;
          v_dados.CNATUTITU      := reg.CNATUTITU;
          v_dados.CCOBEPLAN      := reg.CCOBEPLAN;
          v_dados.CLEI_PLAN      := reg.CLEI_PLAN;
          v_dados.VALOR_MES      := reg.VALOR_MES;
          v_dados.VALOR_MES_ANT  := reg.VALOR_MES_ANT;
          v_dados.VALOR_MES_PROX := reg.VALOR_MES_PROX;
          v_dados.NNUMELOPG      := reg.NNUMELOPG;
          v_dados.ORDEM          := reg.ORDEM;

          pipe row (v_dados);
        end if;
      end loop;
    elsif p_Quadro = '5' and p_tipo = 'A' then
      for reg in (SELECT NNUMEPAGA, NNUMECONT, ID_GUIA, NPROTLOTE, CCODITITU, NNUMEUSUA, CNOMEPRES, CNOMEUSUA, CRAZAEMPR, TITULAR, CPF, RECEITA,
                         CMODAPLAN, CLEI_PLAN, CCOBEPLAN, CNATUTITU,CBENETITU, TIPO_DESPESA, REDE, DGERAPAGA, DPAGAPAGA, NNUMETITU, TIPO,
                         NVALOPACON, PAGO_PRESTADOR, ID_CONTA, DESCRICAO_DESPESA,
                         DATENCONT, CCATELOTE, DCOMPLOTE, NLOCAPRES, POOL_DE_RISCO FROM (
                  SELECT CE.NNUMEPAGA, NVL(CE.ID_CONTA,CE.ID_GUIA) NNUMECONT,CE.ID_GUIA, NPROTLOTE, SUBSTR(CODIGO_TITULAR_BOLETO(CE.NNUMEPAGA),1,16) CCODITITU, ID_USUARIO NNUMEUSUA, CNOMEPRES,
                         USUA.CNOMEUSUA,CRAZAEMPR,SUBSTR(TITU.CNOMEUSUA,1,60) TITULAR,
                         DECODE(CRAZAEMPR,NULL,USUA.C_CPFUSUA,C_CGCEMPR) CPF,
                         SUBSTR(RETORNA_CODIGO_CONTABIL(INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                 CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                 CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,3,CE.SEQUENCIA, CE.ID,CE.TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,p_DataInicio,FORMA_PAGAMENTO,ID_CONTA)),1,20) RECEITA,
                         CE.CMODAPLAN,CE.CLEI_PLAN,CE.CCOBEPLAN,CE.CNATUTITU,CE.CBENETITU,SUBSTR(CE.TIPO_DESPESA,1,20) TIPO_DESPESA, SUBSTR(CE.REDE,1,5) REDE,DGERAPAGA,DVENCPAGA DPAGAPAGA ,CE.NNUMETITU,
                         DECODE(CE.SEQUENCIA, 12, 6, 9, DECODE(CE.ID, 9, 7, 8, 7, 1 ), 1 ) TIPO,
                         VALOR NVALOPACON,
                    DECODE(CE.SEQUENCIA,9,DECODE(ID,8,0,TOTAL_CONTA_HONORARIOS(CE.ID_CONTA) + TOTAL_CONTA_HOSPITALAR(CE.ID_CONTA)),10,TOTAL_GUIA(CE.ID_GUIA),0) PAGO_PRESTADOR
                  ,CE.ID_CONTA,SUBSTR(INTEGRA_CTB_PLANO.RETORNA_DESCRICAO_DESPESA('1',CMODAPLAN,'C',CLEI_PLAN,CNATUTITU,CCOBEPLAN,'1','R',NULL),1,200) DESCRICAO_DESPESA, DATENCONT, CCATELOTE, DCOMPLOTE, NLOCAPRES, CE.POOL_DE_RISCO
                    FROM TMP_CTB_CE_COMPOSICAO_Q15 CE, HSSUSUA USUA, HSSUSUA TITU, HSSEMPR, FINPRES, HSSCONT, HSSLOTE
                           WHERE COMPETENCIA_BASE >= p_DataInicio
                             AND COMPETENCIA_BASE < p_DataFim + 1
                         AND (CE.DCANCPAGA IS NULL OR CE.DCANCPAGA >= DATA_INICIAL)
                         AND CONTABILIZA = 'S'
                         AND CE.ID_USUARIO = USUA.NNUMEUSUA(+)
                         AND USUA.NTITUUSUA = TITU.NNUMEUSUA(+)
                         AND CE.NNUMEEMPR = HSSEMPR.NNUMEEMPR(+)
                         AND CE.ID_PRESTADOR = FINPRES.NNUMEPRES(+)
                         AND CE.ID_CONTA = HSSCONT.NNUMECONT(+)
                         AND HSSCONT.NNUMELOTE = HSSLOTE.NNUMELOTE(+)
                         AND SEQUENCIA IN (9,10,12)
                         AND VALOR <> 0
                  UNION ALL
                  SELECT TO_NUMBER(NULL) NNUMEPAGA,HSSGUIA.NNUMEGUIA, HSSGUIA.NNUMEGUIA ID_GUIA, TO_NUMBER(NULL) NPROTLOTE, HSSTITU.CCODITITU,HSSGUIA.NNUMEUSUA,CNOMEPRES,
                         USUA.CNOMEUSUA,CRAZAEMPR,SUBSTR(TITU.CNOMEUSUA,1,60) TITULAR,
                         DECODE(CRAZAEMPR,NULL,USUA.C_CPFUSUA,C_CGCEMPR) CPF,
                         SUBSTR(RETORNA_CODIGO_CONTABIL(INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(DECODE(NVL(CBENETITU,'1'),'1','B','2','B','3','C','5','5','6','F'),CLEI_PLAN,CMODAPLAN,CNATUTITU,CCOBEPLAN,NVL(CREDEPRES,'C'),
                                                                      CODIGO_RECUPERACAO2(HSSGCAIX.NNUMEGUIA,NULL,TO_CHAR(DLANCBANC,'YYYY'),HSSGUIA.CTIPOGUIA),
                                                                      USUA.NNUMETITU,NULL,3,10,0,DECODE(HSSTITU.NNUMEEMPR,NULL,'PF',DECODE(HSSTITU.CBOLETITU,'S','PFF','PJ')),NVALOGCAIX,' ',TO_DATE(NULL),TO_DATE(NULL),p_DataInicio)),1,20) CODIGO_REC,
                         CMODAPLAN,HSSPLAN.CLEI_PLAN,HSSPLAN.CCOBEPLAN,CNATUTITU,CBENETITU,SUBSTR(CODIGO_RECUPERACAO2(HSSGCAIX.NNUMEGUIA,NULL,TO_CHAR(DLANCBANC,'YYYY'),HSSGUIA.CTIPOGUIA),1,20), NVL(CREDEPRES,'C'),DEMISGUIA,TRUNC(DLANCBANC),USUA.NNUMETITU, 2,
                         DECODE(COPERGCAIX,'C',(NVL(NVALOGCAIX,0)),NVL(NVALOGCAIX,0)*-1) NCREDBANC,TOTAL_GUIA(HSSGUIA.NNUMEGUIA) PAGO_PRESTADOR,0 ID_CONTA, SUBSTR(INTEGRA_CTB_PLANO.RETORNA_DESCRICAO_DESPESA('1',CMODAPLAN,'C',CLEI_PLAN,CNATUTITU,CCOBEPLAN,'2','R',NULL),1,200) DESCRICAO_DESPESA, TO_DATE(NULL), TO_CHAR(NULL), HSSGUIA.DEMISGUIA, HSSGUIA.NLOCAPRES, TO_CHAR(NULL) POOL_DE_RISCO
                    FROM FINBANC,FINLANC,HSSGCAIX,HSSGUIA,HSSUSUA USUA,HSSUSUA TITU,HSSPLAN,FINPRES,HSSTITU,HSSEMPR
                   WHERE DLANCBANC >= p_DataInicio
                     AND DLANCBANC < p_DataFim + 1
                     AND FINBANC.NNUMELANC = FINLANC.NNUMELANC
                     AND FINBANC.NMOVIBANC = HSSGCAIX.NMOVIBANC
                     AND HSSGCAIX.NNUMEGUIA = HSSGUIA.NNUMEGUIA
                     AND HSSGUIA.NNUMEUSUA = USUA.NNUMEUSUA
                     AND USUA.NTITUUSUA = TITU.NNUMEUSUA
                     AND USUA.NNUMEPLAN = HSSPLAN.NNUMEPLAN
                     AND HSSGUIA.NNUMEPRES = FINPRES.NNUMEPRES(+)
                     AND USUA.NNUMETITU = HSSTITU.NNUMETITU
                     AND HSSTITU.NNUMEEMPR = HSSEMPR.NNUMEEMPR(+)
                  UNION ALL
                  SELECT TO_NUMBER(NULL) NNUMEPAGA,TO_NUMBER(NULL) NNUMECONT, TO_NUMBER(NULL) ID_GUIA, TO_NUMBER(NULL) NPROTLOTE, HSSTITU.CCODITITU,HSSCARTE.NNUMEUSUA,TO_CHAR(NULL),
                         USUA.CNOMEUSUA,CRAZAEMPR,SUBSTR(TITU.CNOMEUSUA,1,60) TITULAR,
                         DECODE(CRAZAEMPR,NULL,USUA.C_CPFUSUA,C_CGCEMPR) CPF,
                         SUBSTR(RETORNA_CODIGO_CONTABIL(INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(DECODE(NVL(CBENETITU,'1'),'1','B','2','B','3','C','5','5','6','F'),CLEI_PLAN,CMODAPLAN,CNATUTITU,CCOBEPLAN,' ',
                                                                      ' ',
                                                                      USUA.NNUMETITU,NULL,3,5,0,DECODE(HSSTITU.NNUMEEMPR,NULL,'PF',DECODE(HSSTITU.CBOLETITU,'S','PFF','PJ')),NCREDBANC,' ',TO_DATE(NULL),TO_DATE(NULL),p_DataInicio)),1,20) CODIGO_REC,
                         CMODAPLAN,HSSPLAN.CLEI_PLAN,HSSPLAN.CCOBEPLAN,CNATUTITU,CBENETITU,'CARTEIRINHA' TIPO_DESPESA,' ' REDE,TRUNC(DLANCBANC),TRUNC(DLANCBANC),USUA.NNUMETITU, 2,
                         DECODE(CTIPOLANC,'C',NCREDBANC,-NDEBIBANC) NCREDBANC,0 PAGO_PRESTADOR,0 ID_CONTA, SUBSTR(INTEGRA_CTB_PLANO.RETORNA_DESCRICAO_DESPESA('1',CMODAPLAN,'C',CLEI_PLAN,CNATUTITU,CCOBEPLAN,'2','R',NULL),1,200) DESCRICAO_DESPESA, TO_DATE(NULL), TO_CHAR(NULL), TO_DATE(NULL), TO_NUMBER(NULL), TO_CHAR(NULL) POOL_DE_RISCO
                    FROM FINBANC,FINLANC,HSSCCAIX,HSSCARTE,HSSUSUA USUA,HSSUSUA TITU,HSSPLAN,HSSTITU,HSSEMPR
                   WHERE DLANCBANC >= p_DataInicio
                     AND DLANCBANC < p_DataFim + 1
                     AND FINBANC.NNUMELANC = FINLANC.NNUMELANC
                     AND FINBANC.NMOVIBANC = HSSCCAIX.NMOVIBANC
                     AND HSSCCAIX.NNUMECARTE = HSSCARTE.NNUMECARTE
                     AND HSSCARTE.NNUMEUSUA = USUA.NNUMEUSUA
                     AND USUA.NTITUUSUA = TITU.NNUMEUSUA
                     AND USUA.NNUMEPLAN = HSSPLAN.NNUMEPLAN
                     AND USUA.NNUMETITU = HSSTITU.NNUMETITU
                     AND HSSTITU.NNUMEEMPR = HSSEMPR.NNUMEEMPR(+)
                   UNION ALL
                  SELECT TO_NUMBER(NULL) NNUMEPAGA,CTBLANCA.NLCTOLANCA, TO_NUMBER(NULL) ID_GUIA,  TO_NUMBER(NULL) NPROTLOTE,HSSTITU.CCODITITU,TO_NUMBER(NULL) NNUMEUSUA,TO_CHAR(NULL) CNOMEPRES,
                         SUBSTR(CHISTLANCA,1,60) CNOMEUSUA,CRAZAEMPR,TO_CHAR(NULL) TITULAR,
                         C_CGCEMPR CPF,
                         SUBSTR(RETORNA_CODIGO_CONTABIL(CTBPLANO.NNUMEPLANO),1,20),
                         SUBSTR(CCODITITU,5,1) CMODAPLAN, SUBSTR(CCODITITU,10,1) CLEI_PLAN,SUBSTR(CCODITITU,12,1) CCOBEPLAN,SUBSTR(CCODITITU,11,1) CNATUTITU, CBENETITU,TO_CHAR(NULL) TIPO_DESPESA, TO_CHAR(NULL) REDE,DDATALANCA,TRUNC(DDATALANCA),HSSTITU.NNUMETITU, 3,
                         NVALOPGCTB NVALOLANCA,0,0 ID_CONTA,SUBSTR(INTEGRA_CTB_PLANO.RETORNA_DESCRICAO_DESPESA('1',SUBSTR(CCODITITU,5,1),'C',SUBSTR(CCODITITU,10,1),SUBSTR(CCODITITU,11,1),SUBSTR(CCODITITU,12,1),'3','R',NULL),1,200) DESCRICAO_DESPESA,
                         TO_DATE(NULL), TO_CHAR(NULL), TO_DATE(NULL), TO_NUMBER(NULL), TO_CHAR(NULL) POOL_DE_RISCO
                    FROM CTBLANCA,HSSPGCTB,HSSPAGA,HSSTITU,HSSEMPR,CTBPLANO
                   WHERE DDATALANCA >= p_DataInicio
                     AND DDATALANCA <= p_DataFim
                     AND CFLAGLANCA IN ('30','31')
                     AND CTBLANCA.NNUMELANCA = HSSPGCTB.NNUMELANCA(+)
                     AND CNOTAPGCTB = 'E' AND CTIPOPGCTB = 'E'
                     AND HSSPGCTB.NNUMEPAGA = HSSPAGA.NNUMEPAGA
                     AND HSSPAGA.NNUMETITU = HSSTITU.NNUMETITU
                     AND HSSTITU.NNUMEEMPR = HSSEMPR.NNUMEEMPR
                     AND CTBLANCA.NCTACPLANO = CTBPLANO.NNUMEPLANO
                     AND CTBPLANO.NNUMEPLANO IN (SELECT NRECUPLANO FROM CTBPLDAS)
                   UNION ALL
                  SELECT TO_NUMBER(NULL) NNUMEPAGA,CTBLANCA.NLCTOLANCA, TO_NUMBER(NULL) ID_GUIA, TO_NUMBER(NULL) NPROTLOTE,HSSTITU.CCODITITU,TO_NUMBER(NULL) NNUMEUSUA, TO_CHAR(NULL) CNOMEPRES,
                         SUBSTR(CHISTLANCA,1,60) CNOMEUSUA,CRAZAEMPR,TO_CHAR(NULL) TITULAR,
                         C_CGCEMPR CPF,
                         SUBSTR(RETORNA_CODIGO_CONTABIL(CTBPLANO.NNUMEPLANO),1,20),
                         SUBSTR(CCODITITU,5,1) CMODAPLAN, SUBSTR(CCODITITU,10,1) CLEI_PLAN,SUBSTR(CCODITITU,12,1) CCOBEPLAN,SUBSTR(CCODITITU,11,1) CNATUTITU, CBENETITU, TO_CHAR(NULL) TIPO_DESPESA, TO_CHAR(NULL) REDE,DDATALANCA,TRUNC(DDATALANCA),HSSTITU.NNUMETITU, 3,
                         NVALOPGCTB * -1 NVALOLANCA,0,0 ID_CONTA, SUBSTR(INTEGRA_CTB_PLANO.RETORNA_DESCRICAO_DESPESA('1',SUBSTR(CCODITITU,5,1),'C',SUBSTR(CCODITITU,10,1),SUBSTR(CCODITITU,11,1),SUBSTR(CCODITITU,12,1),'3','R',NULL),1,200) DESCRICAO_DESPESA,
                         TO_DATE(NULL), TO_CHAR(NULL), TO_DATE(NULL), TO_NUMBER(NULL), TO_CHAR(NULL) POOL_DE_RISCO
                    FROM CTBLANCA,HSSPGCTB,HSSPAGA,HSSTITU,HSSEMPR,CTBPLANO
                   WHERE DDATALANCA >= p_DataInicio
                     AND DDATALANCA <= p_DataFim
                     AND CFLAGLANCA IN ('30','31')
                     AND CTBLANCA.NNUMELANCA = HSSPGCTB.NNUMELANCA
                     AND CNOTAPGCTB = 'E' AND CTIPOPGCTB = 'E'
                     AND HSSPGCTB.NNUMEPAGA = HSSPAGA.NNUMEPAGA
                     AND HSSPAGA.NNUMETITU = HSSTITU.NNUMETITU
                     AND HSSTITU.NNUMEEMPR = HSSEMPR.NNUMEEMPR
                     AND CTBLANCA.NCTADPLANO = CTBPLANO.NNUMEPLANO
                     AND CTBPLANO.NNUMEPLANO IN (SELECT NRECUPLANO FROM CTBPLDAS)
                   UNION ALL
                  SELECT TO_NUMBER(NULL) NNUMEPAGA,CTBLANCA.NLCTOLANCA, TO_NUMBER(NULL) ID_GUIA, TO_NUMBER(NULL) NPROTLOTE,HSSTITU.CCODITITU,TO_NUMBER(NULL) NNUMEUSUA, TO_CHAR(NULL) CNOMEPRES,
                         SUBSTR(CHISTLANCA,1,60) CNOMEUSUA,CRAZAEMPR,TO_CHAR(NULL) TITULAR,
                         C_CGCEMPR CPF,
                         SUBSTR(RETORNA_CODIGO_CONTABIL(CTBPLANO.NNUMEPLANO),1,20),
                         SUBSTR(CCODITITU,5,1) CMODAPLAN, SUBSTR(CCODITITU,10,1) CLEI_PLAN,SUBSTR(CCODITITU,12,1) CCOBEPLAN,SUBSTR(CCODITITU,11,1) CNATUTITU, CBENETITU, TO_CHAR(NULL) TIPO_DESPESA, TO_CHAR(NULL) REDE,DDATALANCA,TRUNC(DDATALANCA),HSSTITU.NNUMETITU, 3,
                         NVALOLANCA NVALOLANCA,0,0 ID_CONTA,SUBSTR(INTEGRA_CTB_PLANO.RETORNA_DESCRICAO_DESPESA('1',SUBSTR(CCODITITU,5,1),'C',SUBSTR(CCODITITU,10,1),SUBSTR(CCODITITU,11,1),SUBSTR(CCODITITU,12,1),'3','R',NULL),1,200) DESCRICAO_DESPESA,
                         TO_DATE(NULL), TO_CHAR(NULL), TO_DATE(NULL), TO_NUMBER(NULL), TO_CHAR(NULL) POOL_DE_RISCO
                    FROM CTBLANCA,HSSPGCTB,HSSPAGA,HSSTITU,HSSEMPR,CTBPLANO
                   WHERE DDATALANCA >= p_DataInicio
                     AND DDATALANCA <= p_DataFim
                     AND CFLAGLANCA IN ('30','31')
                     AND CTBLANCA.NNUMELANCA = HSSPGCTB.NNUMELANCA(+)
                     AND HSSPGCTB.NNUMELANCA IS NULL
                     AND HSSPGCTB.NNUMEPAGA = HSSPAGA.NNUMEPAGA(+)
                     AND HSSPAGA.NNUMETITU = HSSTITU.NNUMETITU(+)
                     AND HSSTITU.NNUMEEMPR = HSSEMPR.NNUMEEMPR(+)
                     AND CTBLANCA.NCTACPLANO = CTBPLANO.NNUMEPLANO(+)
                     AND CTBPLANO.NNUMEPLANO IN (SELECT NRECUPLANO FROM CTBPLDAS)
                   UNION ALL
                  SELECT TO_NUMBER(NULL) NNUMEPAGA,CTBLANCA.NLCTOLANCA, TO_NUMBER(NULL) ID_GUIA, TO_NUMBER(NULL) NPROTLOTE,HSSTITU.CCODITITU,TO_NUMBER(NULL) NNUMEUSUA, TO_CHAR(NULL) CNOMEPRES,
                         SUBSTR(CHISTLANCA,1,60) CNOMEUSUA,CRAZAEMPR,TO_CHAR(NULL) TITULAR,
                         C_CGCEMPR CPF,
                         SUBSTR(RETORNA_CODIGO_CONTABIL(CTBPLANO.NNUMEPLANO),1,20),
                         SUBSTR(CCODITITU,5,1) CMODAPLAN, SUBSTR(CCODITITU,10,1) CLEI_PLAN,SUBSTR(CCODITITU,12,1) CCOBEPLAN,SUBSTR(CCODITITU,11,1) CNATUTITU, CBENETITU, TO_CHAR(NULL) TIPO_DESPESA, TO_CHAR(NULL) REDE,DDATALANCA,TRUNC(DDATALANCA),HSSTITU.NNUMETITU, 3,
                         NVALOLANCA * -1 NVALOLANCA,0,0 ID_CONTA,SUBSTR(INTEGRA_CTB_PLANO.RETORNA_DESCRICAO_DESPESA('1',SUBSTR(CCODITITU,5,1),'C',SUBSTR(CCODITITU,10,1),SUBSTR(CCODITITU,11,1),SUBSTR(CCODITITU,12,1),'3','R',NULL),1,200) DESCRICAO_DESPESA,
                         TO_DATE(NULL), TO_CHAR(NULL), TO_DATE(NULL), TO_NUMBER(NULL), TO_CHAR(NULL) POOL_DE_RISCO
                    FROM CTBLANCA,HSSPGCTB,HSSPAGA,HSSTITU,HSSEMPR,CTBPLANO
                   WHERE DDATALANCA >= p_DataInicio
                     AND DDATALANCA <= p_DataFim
                     AND CFLAGLANCA IN ('30','31')
                     AND CTBLANCA.NNUMELANCA = HSSPGCTB.NNUMELANCA(+)
                     AND HSSPGCTB.NNUMELANCA IS NULL
                     AND HSSPGCTB.NNUMEPAGA = HSSPAGA.NNUMEPAGA(+)
                     AND HSSPAGA.NNUMETITU = HSSTITU.NNUMETITU(+)
                     AND HSSTITU.NNUMEEMPR = HSSEMPR.NNUMEEMPR(+)
                     AND CTBLANCA.NCTADPLANO = CTBPLANO.NNUMEPLANO(+)
                     AND CTBPLANO.NNUMEPLANO IN (SELECT NRECUPLANO FROM CTBPLDAS)
                   UNION ALL
                  SELECT CE.NNUMEPAGA, HSSADPR.NNUMECONT, TO_NUMBER(NULL) ID_GUIA, HSSLOTE.NPROTLOTE, SUBSTR(CODIGO_TITULAR_BOLETO(CE.NNUMEPAGA),1,16) CCODITITU, HSSADPR.NREFEUSUA NNUMEUSUA,
                         FINPRES.CNOMEPRES, DECODE(HSSUSUA.CNOMEUSUA,NULL,'NAO IDENTIFICADO',HSSUSUA.CNOMEUSUA) CNOMEUSUA, CRAZAEMPR, SUBSTR(NOME_TITULAR_BOLETO(CE.NNUMEPAGA),1,60) TITULAR,
                         DECODE(CRAZAEMPR,NULL,HSSUSUA.C_CPFUSUA,C_CGCEMPR) CPF,
                         SUBSTR(RETORNA_CODIGO_CONTABIL(INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                      CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                      CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,3,
                                                                      CE.SEQUENCIA,CE.ID,CE.TIPO_PESSOA,VALOR,
                                                                      CE.DESPESA,CE.DPAGAPAGA,CE.DCREDPAGA,p_DataInicio,FORMA_PAGAMENTO,ID_CONTA)),1,20) RECEITA,
                         CE.CMODAPLAN, CE.CLEI_PLAN, CE.CCOBEPLAN, CE.CNATUTITU, CE.CBENETITU, SUBSTR(CE.TIPO_DESPESA,1,20) TIPO_DESPESA,
                         SUBSTR(CE.REDE,1,5) REDE, CE.DGERAPAGA, CE.DPAGAPAGA, CE.NNUMETITU,DECODE(CE.SEQUENCIA, 12, 6, 9, DECODE(CE.ID, 9, 7, 8, 7, 4 ), 4 ) TIPO, CE.VALOR, 0 PAGO_PRESTADOR, CE.ID_CONTA,  SUBSTR(INTEGRA_CTB_PLANO.RETORNA_DESCRICAO_DESPESA('1',CE.CMODAPLAN,'C',CE.CLEI_PLAN,CE.CNATUTITU,CE.CCOBEPLAN,'4','R',NULL),1,200) DESCRICAO_DESPESA, DATENCONT, CCATELOTE, DCOMPLOTE, NLOCAPRES, CE.POOL_DE_RISCO
                    FROM TMP_CTB_CE_COMPOSICAO_Q15 CE, HSSADPR, HSSCONT, HSSLOTE, FINPRES, HSSUSUA, HSSCLCON, HSSTITU, HSSEMPR
                   WHERE CE.SEQUENCIA IN (7,15)
                     AND CONTABILIZA = 'S'
                     AND CE.NNUMEADPR = HSSADPR.NNUMEADPR
                     AND HSSADPR.NNUMECONT IS NOT NULL
                     AND HSSADPR.NNUMEA550R IS NULL
                     AND HSSADPR.NNUMECONT  = HSSCONT.NNUMECONT
                     AND HSSCONT.NNUMELOTE  = HSSLOTE.NNUMELOTE
                     AND HSSCONT.NNUMEPRES  = FINPRES.NNUMEPRES
                     AND HSSADPR.NREFEUSUA  = HSSUSUA.NNUMEUSUA(+)
                     AND HSSCONT.NNUMECLCON = HSSCLCON.NNUMECLCON(+)
                     AND HSSUSUA.NNUMETITU  = HSSTITU.NNUMETITU(+)
                     AND CE.NNUMEEMPR       = HSSEMPR.NNUMEEMPR(+)
                     AND CE.COMPETENCIA_BASE >= p_DataInicio
                     AND CE.COMPETENCIA_BASE < p_DataFim + 1
                   UNION ALL
                  SELECT CE.NNUMEPAGA, HSSADPR.NNUMEGUIA, HSSADPR.NNUMEGUIA ID_GUIA, TO_NUMBER(NULL) NPROTLOTE, SUBSTR(CODIGO_TITULAR_BOLETO(CE.NNUMEPAGA),1,16) CCODITITU, HSSADPR.NREFEUSUA NNUMEUSUA,
                         FINPRES.CNOMEPRES, DECODE(HSSUSUA.CNOMEUSUA,NULL,'NAO IDENTIFICADO',HSSUSUA.CNOMEUSUA) CNOMEUSUA, CRAZAEMPR, SUBSTR(NOME_TITULAR_BOLETO(CE.NNUMEPAGA),1,60) TITULAR,
                         DECODE(CRAZAEMPR,NULL,HSSUSUA.C_CPFUSUA,C_CGCEMPR) CPF,
                         SUBSTR(RETORNA_CODIGO_CONTABIL(INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                      CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                      CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,3,
                                                                      CE.SEQUENCIA,CE.ID,CE.TIPO_PESSOA,VALOR,
                                                                      CE.DESPESA,CE.DPAGAPAGA,CE.DCREDPAGA,p_DataInicio,FORMA_PAGAMENTO,ID_CONTA)),1,20) RECEITA,
                         CE.CMODAPLAN, CE.CLEI_PLAN, CE.CCOBEPLAN, CE.CNATUTITU, CE.CBENETITU, SUBSTR(CE.TIPO_DESPESA,1,20) TIPO_DESPESA,
                         SUBSTR(CE.REDE,1,5) REDE, CE.DGERAPAGA, CE.DPAGAPAGA, CE.NNUMETITU,DECODE(CE.SEQUENCIA, 12, 6, 9, DECODE(CE.ID, 9, 7, 8, 7, 5 ), 5 ) TIPO, CE.VALOR, 0 PAGO_PRESTADOR,CE.ID_CONTA, SUBSTR(INTEGRA_CTB_PLANO.RETORNA_DESCRICAO_DESPESA('1',CE.CMODAPLAN,'C',CE.CLEI_PLAN,CE.CNATUTITU,CE.CCOBEPLAN,'5','R',NULL),1,200) DESCRICAO_DESPESA, TO_DATE(NULL), TO_CHAR(NULL), HSSGUIA.DEMISGUIA, HSSGUIA.NLOCAPRES, CE.POOL_DE_RISCO
                    FROM TMP_CTB_CE_COMPOSICAO_Q15 CE, HSSADPR, HSSGUIA, FINPRES, HSSUSUA, HSSTITU, HSSEMPR
                   WHERE CE.SEQUENCIA IN (7,15)
                     AND CONTABILIZA = 'S'
                     AND CE.NNUMEADPR = HSSADPR.NNUMEADPR
                     AND HSSADPR.NNUMEGUIA = HSSGUIA.NNUMEGUIA
                     AND HSSGUIA.NNUMEPRES = FINPRES.NNUMEPRES
                     AND HSSADPR.NNUMEA550R IS NULL
                     AND HSSADPR.NREFEUSUA = HSSUSUA.NNUMEUSUA(+)
                     AND HSSUSUA.NNUMETITU = HSSTITU.NNUMETITU(+)
                     AND CE.NNUMEEMPR      = HSSEMPR.NNUMEEMPR(+)
                     AND CE.COMPETENCIA_BASE >= p_DataInicio
                     AND CE.COMPETENCIA_BASE < p_DataFim + 1
                  ) ORDER BY 21,11,09
                )loop

        v_dados.NNUMEPAGA      := reg.NNUMEPAGA;
        v_dados.NNUMECONT      := reg.NNUMECONT;
        v_dados.ID_GUIA        := reg.ID_GUIA;
        v_dados.CCODITITU      := reg.CCODITITU;
        v_dados.NNUMEUSUA      := reg.NNUMEUSUA;
        v_dados.ID_USUARIO     := reg.NNUMEUSUA;
        v_dados.TITULAR        := reg.TITULAR;
        v_dados.PARTIDA        := reg.RECEITA;
        v_dados.CMODAPLAN      := reg.CMODAPLAN;
        v_dados.CLEI_PLAN      := reg.CLEI_PLAN;
        v_dados.CCOBEPLAN      := reg.CCOBEPLAN;
        v_dados.CNATUTITU      := reg.CNATUTITU;
        v_dados.CBENETITU      := reg.CBENETITU;
        v_dados.TIPO_DESPESA   := reg.TIPO_DESPESA;
        v_dados.REDE           := reg.REDE;
        v_dados.DGERAPAGA      := reg.DGERAPAGA;
        v_dados.DPAGAPAGA      := reg.DPAGAPAGA;
        v_dados.NNUMETITU      := reg.NNUMETITU;
        v_dados.VALOR          := reg.NVALOPACON;
        v_dados.ID_CONTA       := reg.ID_CONTA;
        v_dados.POOL_DE_RISCO  := reg.POOL_DE_RISCO;
        v_dados.PAGO_PRESTADOR := reg.PAGO_PRESTADOR;
        v_dados.SEQUENCIA      := reg.TIPO;

        pipe row (v_dados);
      end loop;
    elsif (p_Quadro = '6' or p_Quadro = '10') and p_tipo = 'A' then
      for reg in (SELECT TITULAR, DCONTTITU, DVIGETITU, DVENCPAGA, ID_USUARIO, NDOCUPAGA, NNUMEPAGA, DGERAPAGA, DATA_INICIAL, DATA_FINAL, CCODITITU, CMODAPLAN, CBENETITU, CNATUTITU,CCOBEPLAN,CLEI_PLAN,
                         COMPETENCIA_BASE_RN314, SEQUENCIA,DESCRICAO,NVMENPAGA,NNUMEPLAN,DCREDPAGA,NVENCPAGA,
                         PARTIDA,
                         CONTRA_PARTIDA,
                         SUM(VALOR) VALOR, POOL_DE_RISCO, DCANCPAGA, CCTB_CONGE, NNUMETITU,DINATPAGA
                    FROM (SELECT TITULAR, DCONTTITU, DVIGETITU, DVENCPAGA, ID_USUARIO, NDOCUPAGA, NNUMEPAGA, DGERAPAGA, DATA_INICIAL, DATA_FINAL, CCODITITU, CMODAPLAN, CBENETITU, CNATUTITU,CCOBEPLAN,CLEI_PLAN,
                                 COMPETENCIA_BASE_RN314, SEQUENCIA,DESCRICAO,NVMENPAGA,NNUMEPLAN,DCREDPAGA,NVENCPAGA,
                                 (CASE WHEN VALOR < 0 THEN CONTRA_PARTIDA ELSE PARTIDA END) PARTIDA,
                                 (CASE WHEN VALOR < 0 THEN PARTIDA ELSE CONTRA_PARTIDA END) CONTRA_PARTIDA,
                                 VALOR, POOL_DE_RISCO, DCANCPAGA, CCTB_CONGE, NNUMETITU,DINATPAGA
                             FROM (SELECT SUBSTR(NOME_TITULAR_BOLETO(CE.NNUMEPAGA),1,60) TITULAR, DCONTTITU, DVIGETITU, CE.DVENCPAGA, ID_USUARIO, CE.NDOCUPAGA, CE.NNUMEPAGA, CE.DGERAPAGA, DINICPAGA DATA_INICIAL, DFINAPAGA DATA_FINAL, SUBSTR(RETORNA_CODIGO_CONTRATO(NNUMETITU),1,16) CCODITITU, CE.CMODAPLAN, CE.CBENETITU,CE.CNATUTITU,CE.CCOBEPLAN,CE.CLEI_PLAN,
                                          COMPETENCIA_BASE_RN314, SEQUENCIA,DESCRICAO,CE.NVMENPAGA,CE.NNUMEPLAN,CE.DCREDPAGA,CE.NVENCPAGA,
                                          INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                                       CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                                       CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,1,CE.SEQUENCIA, CE.ID,CE.TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,SYSDATE,FORMA_PAGAMENTO,ID_CONTA) PARTIDA,
                                          INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                                       CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                                       CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,2,CE.SEQUENCIA, CE.ID,CE.TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,SYSDATE,FORMA_PAGAMENTO,ID_CONTA) CONTRA_PARTIDA,
                                          VALOR, POOL_DE_RISCO POOL_DE_RISCO, CE.DCANCPAGA, CONTABILIZA CCTB_CONGE, CE.NNUMETITU,DINATPAGA
                                     FROM TMP_CTB_CE_COMPOSICAO_Q15 CE
                                    WHERE COMPETENCIA_BASE_RN314 >= p_DataInicio
                                      AND COMPETENCIA_BASE_RN314 <= LAST_DAY(p_DataInicio) AND (DCANCPAGA IS NULL OR DCANCPAGA >= COMPETENCIA_BASE_RN314) AND (DINATPAGA IS NULL OR DINATPAGA >= COMPETENCIA_BASE_RN314)
                                      AND CONTABILIZA = 'S'
                                      AND VALOR <> 0
                                    UNION ALL
                                   SELECT TITULAR, DCONTTITU, DVIGETITU, CTB_CE.DVENCPAGA, TO_NUMBER(NULL) ID_USUARIO, CTB_CE.NDOCUPAGA, CTB_CE.NNUMEPAGA, CTB_CE.DGERAPAGA, DINICPAGA DATA_INICIAL, DFINAPAGA DATA_FINAL, CCODITITU,CMODAPLAN,CBENETITU,CNATUTITU,CCOBEPLAN,CLEI_PLAN,
                                          COMPETENCIA_BASE, 99, 'IR' DESCRICAO, CTB_CE.NVMENPAGA,CTB_CE.NNUMEPLAN,CTB_CE.DCREDPAGA,CTB_CE.NVENCPAGA, v_nirspplano PARTIDA,
                                          INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CBENETITU,CLEI_PLAN,CMODAPLAN,
                                                                                         CNATUTITU,CCOBEPLAN,NULL,
                                                                                         ' ',NNUMETITU,NNUMEPAGA,1,1, 0,TIPO_PESSOA,0,' ',DPAGAPAGA,DCREDPAGA) CONTRA_PARTIDA,
                                          (NIR__NOTAF *-1) VALOR, SUBSTR(FUN_CONTRATO_POOL_DE_RISCO(CTB_CE.NNUMETITU,CTB_CE.COMPETENCIA_BASE),1,1) POOL_DE_RISCO, DCANCPAGA, CCTB_CONGE, NNUMETITU,DINATPAGA
                                     FROM CTB_CE
                                    WHERE COMPETENCIA_BASE BETWEEN p_DataInicio AND LAST_DAY(p_DataInicio) AND (DCANCPAGA IS NULL OR DCANCPAGA >= DINICPAGA) AND (DINATPAGA IS NULL OR DINATPAGA >= DINICPAGA)
                                      AND CCTB_CONGE = 'S'
                                      AND CCTB_LOPG = 'S'
                                      AND NIR__NOTAF <> 0
                                      AND (p_cceconf NOT IN('8','9','10') OR NOT EXISTS (SELECT NNUMENOTAF FROM HSSIPAGA WHERE NNUMENOTAF = CTB_CE.NNUMENOTAF))
                                    UNION ALL
                                   SELECT TITULAR, DCONTTITU, DVIGETITU, CTB_CE.DVENCPAGA, TO_NUMBER(NULL) ID_USUARIO, CTB_CE.NDOCUPAGA, CTB_CE.NNUMEPAGA, CTB_CE.DGERAPAGA, DINICPAGA DATA_INICIAL, DFINAPAGA DATA_FINAL, CCODITITU,CMODAPLAN,CBENETITU,CNATUTITU,CCOBEPLAN,CLEI_PLAN,
                                          COMPETENCIA_BASE, 99, 'ISS' DESCRICAO, CTB_CE.NVMENPAGA,CTB_CE.NNUMEPLAN,CTB_CE.DCREDPAGA,CTB_CE.NVENCPAGA, v_niss_plano PARTIDA,
                                          INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CBENETITU,CLEI_PLAN,CMODAPLAN,
                                                                                         CNATUTITU,CCOBEPLAN,NULL,
                                                                                         ' ',NNUMETITU,NNUMEPAGA,1,1, 0,TIPO_PESSOA,0,' ',DPAGAPAGA,DCREDPAGA) CONTRA_PARTIDA,
                                          (NISSQNOTAF *-1) VALOR, SUBSTR(FUN_CONTRATO_POOL_DE_RISCO(CTB_CE.NNUMETITU,CTB_CE.COMPETENCIA_BASE),1,1) POOL_DE_RISCO, DCANCPAGA, CCTB_CONGE, NNUMETITU,DINATPAGA
                                     FROM CTB_CE
                                    WHERE COMPETENCIA_BASE BETWEEN p_DataInicio AND LAST_DAY(p_DataInicio) AND (DCANCPAGA IS NULL OR DCANCPAGA >= DINICPAGA) AND (DINATPAGA IS NULL OR DINATPAGA >= DINICPAGA)
                                      AND CCTB_CONGE = 'S'
                                      AND CCTB_LOPG = 'S'
                                      AND NISSQNOTAF <> 0
                                      AND (p_cceconf NOT IN('8','9','10') OR NOT EXISTS (SELECT NNUMENOTAF FROM HSSIPAGA WHERE NNUMENOTAF = CTB_CE.NNUMENOTAF))
                                    UNION ALL
                                   SELECT TITULAR, DCONTTITU, DVIGETITU, CTB_CE.DVENCPAGA, TO_NUMBER(NULL) ID_USUARIO, CTB_CE.NDOCUPAGA, CTB_CE.NNUMEPAGA, CTB_CE.DGERAPAGA, DINICPAGA DATA_INICIAL, DFINAPAGA DATA_FINAL, CCODITITU,CMODAPLAN,CBENETITU,CNATUTITU,CCOBEPLAN,CLEI_PLAN,
                                          COMPETENCIA_BASE, 99, 'INSS' DESCRICAO, CTB_CE.NVMENPAGA,CTB_CE.NNUMEPLAN,CTB_CE.DCREDPAGA,CTB_CE.NVENCPAGA, v_ninnfplano PARTIDA,
                                          INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CBENETITU,CLEI_PLAN,CMODAPLAN,
                                                                                         CNATUTITU,CCOBEPLAN,NULL,
                                                                                         ' ',NNUMETITU,NNUMEPAGA,1,1, 0,TIPO_PESSOA,0,' ',DPAGAPAGA,DCREDPAGA) CONTRA_PARTIDA,
                                          (NINSSNOTAF *-1) VALOR, SUBSTR(FUN_CONTRATO_POOL_DE_RISCO(CTB_CE.NNUMETITU,CTB_CE.COMPETENCIA_BASE),1,1) POOL_DE_RISCO, DCANCPAGA, CCTB_CONGE, NNUMETITU,DINATPAGA
                                     FROM CTB_CE
                                    WHERE COMPETENCIA_BASE BETWEEN p_DataInicio AND LAST_DAY(p_DataInicio) AND (DCANCPAGA IS NULL OR DCANCPAGA >= DINICPAGA) AND (DINATPAGA IS NULL OR DINATPAGA >= DINICPAGA)
                                      AND CCTB_CONGE = 'S'
                                      AND CCTB_LOPG = 'S'
                                      AND NINSSNOTAF <> 0
                                      AND (p_cceconf NOT IN('8','9','10') OR NOT EXISTS (SELECT NNUMENOTAF FROM HSSIPAGA WHERE NNUMENOTAF = CTB_CE.NNUMENOTAF))
                                    UNION ALL
                                   SELECT TITULAR, DCONTTITU, DVIGETITU, CTB_CE.DVENCPAGA, TO_NUMBER(NULL) ID_USUARIO, CTB_CE.NDOCUPAGA, CTB_CE.NNUMEPAGA, CTB_CE.DGERAPAGA, DINICPAGA DATA_INICIAL, DFINAPAGA DATA_FINAL, CCODITITU,CMODAPLAN,CBENETITU,CNATUTITU,CCOBEPLAN,CLEI_PLAN,
                                          COMPETENCIA_BASE, 99, 'PIS' DESCRICAO, CTB_CE.NVMENPAGA,CTB_CE.NNUMEPLAN,CTB_CE.DCREDPAGA,CTB_CE.NVENCPAGA, v_npis_plano PARTIDA,
                                          INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CBENETITU,CLEI_PLAN,CMODAPLAN,
                                                                                         CNATUTITU,CCOBEPLAN,NULL,
                                                                                         ' ',NNUMETITU,NNUMEPAGA,1,1, 0,TIPO_PESSOA,0,' ',DPAGAPAGA,DCREDPAGA) CONTRA_PARTIDA,
                                          (NPIS_NOTAF *-1) VALOR , SUBSTR(FUN_CONTRATO_POOL_DE_RISCO(CTB_CE.NNUMETITU,CTB_CE.COMPETENCIA_BASE),1,1) POOL_DE_RISCO, DCANCPAGA, CCTB_CONGE, NNUMETITU,DINATPAGA
                                     FROM CTB_CE
                                    WHERE COMPETENCIA_BASE BETWEEN p_DataInicio AND LAST_DAY(p_DataInicio) AND (DCANCPAGA IS NULL OR DCANCPAGA >= DINICPAGA) AND (DINATPAGA IS NULL OR DINATPAGA >= DINICPAGA)
                                      AND CCTB_CONGE = 'S'
                                      AND CCTB_LOPG = 'S'
                                      AND NPIS_NOTAF <> 0
                                      AND (p_cceconf NOT IN('8','9','10') OR NOT EXISTS (SELECT NNUMENOTAF FROM HSSIPAGA WHERE NNUMENOTAF = CTB_CE.NNUMENOTAF))
                                    UNION ALL
                                   SELECT TITULAR, DCONTTITU, DVIGETITU, CTB_CE.DVENCPAGA, TO_NUMBER(NULL) ID_USUARIO, CTB_CE.NDOCUPAGA, CTB_CE.NNUMEPAGA, CTB_CE.DGERAPAGA, DINICPAGA DATA_INICIAL, DFINAPAGA DATA_FINAL, CCODITITU,CMODAPLAN,CBENETITU,CNATUTITU,CCOBEPLAN,CLEI_PLAN,
                                          COMPETENCIA_BASE, 99, 'COFINS' DESCRICAO, CTB_CE.NVMENPAGA,CTB_CE.NNUMEPLAN,CTB_CE.DCREDPAGA,CTB_CE.NVENCPAGA, v_ncofiplano PARTIDA,
                                          INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CBENETITU,CLEI_PLAN,CMODAPLAN,
                                                                                         CNATUTITU,CCOBEPLAN,NULL,
                                                                                         ' ',NNUMETITU,NNUMEPAGA,1,1, 0,TIPO_PESSOA,0,' ',DPAGAPAGA,DCREDPAGA) CONTRA_PARTIDA,
                                          (NCOFINOTAF *-1) VALOR ,  SUBSTR(FUN_CONTRATO_POOL_DE_RISCO(CTB_CE.NNUMETITU,CTB_CE.COMPETENCIA_BASE),1,1) POOL_DE_RISCO, DCANCPAGA, CCTB_CONGE, NNUMETITU,DINATPAGA
                                     FROM CTB_CE
                                    WHERE COMPETENCIA_BASE BETWEEN p_DataInicio AND LAST_DAY(p_DataInicio) AND (DCANCPAGA IS NULL OR DCANCPAGA >= DINICPAGA) AND (DINATPAGA IS NULL OR DINATPAGA >= DINICPAGA)
                                      AND CCTB_CONGE = 'S'
                                      AND CCTB_LOPG = 'S'
                                      AND NCOFINOTAF <> 0
                                      AND (p_cceconf NOT IN('8','9','10') OR NOT EXISTS (SELECT NNUMENOTAF FROM HSSIPAGA WHERE NNUMENOTAF = CTB_CE.NNUMENOTAF))
                                    UNION ALL
                                   SELECT TITULAR, DCONTTITU, DVIGETITU, CTB_CE.DVENCPAGA, TO_NUMBER(NULL) ID_USUARIO, CTB_CE.NDOCUPAGA, CTB_CE.NNUMEPAGA, CTB_CE.DGERAPAGA, DINICPAGA DATA_INICIAL, DFINAPAGA DATA_FINAL, CCODITITU,CMODAPLAN,CBENETITU,CNATUTITU,CCOBEPLAN,CLEI_PLAN,
                                          COMPETENCIA_BASE, 99, 'CSLL' DESCRICAO, CTB_CE.NVMENPAGA,CTB_CE.NNUMEPLAN,CTB_CE.DCREDPAGA,CTB_CE.NVENCPAGA, v_ncsllplano PARTIDA,
                                          INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CBENETITU,CLEI_PLAN,CMODAPLAN,
                                                                                         CNATUTITU,CCOBEPLAN,NULL,
                                                                                         ' ',NNUMETITU,NNUMEPAGA,1,1, 0,TIPO_PESSOA,0,' ',DPAGAPAGA,DCREDPAGA) CONTRA_PARTIDA,
                                          (NCSLLNOTAF *-1) VALOR, SUBSTR(FUN_CONTRATO_POOL_DE_RISCO(CTB_CE.NNUMETITU,CTB_CE.COMPETENCIA_BASE),1,1) POOL_DE_RISCO, DCANCPAGA, CCTB_CONGE, NNUMETITU,DINATPAGA
                                     FROM CTB_CE
                                    WHERE COMPETENCIA_BASE BETWEEN p_DataInicio AND LAST_DAY(p_DataInicio) AND (DCANCPAGA IS NULL OR DCANCPAGA >= DINICPAGA) AND (DINATPAGA IS NULL OR DINATPAGA >= DINICPAGA)
                                      AND CCTB_CONGE = 'S'
                                      AND CCTB_LOPG = 'S'
                                      AND NCSLLNOTAF <> 0
                                      AND (p_cceconf NOT IN('8','9','10') OR NOT EXISTS (SELECT NNUMENOTAF FROM HSSIPAGA WHERE NNUMENOTAF = CTB_CE.NNUMENOTAF))
                                    UNION ALL
                                   SELECT TITULAR, DCONTTITU, DVIGETITU, CTB_CE.DVENCPAGA, TO_NUMBER(NULL) ID_USUARIO, CTB_CE.NDOCUPAGA, CTB_CE.NNUMEPAGA, CTB_CE.DGERAPAGA, DINICPAGA DATA_INICIAL, DFINAPAGA DATA_FINAL, CCODITITU,CMODAPLAN,CBENETITU,CNATUTITU,CCOBEPLAN,CLEI_PLAN,
                                          COMPETENCIA_BASE, 2, 'PERMUTA' DESCRICAO, CTB_CE.NVMENPAGA,CTB_CE.NNUMEPLAN,CTB_CE.DCREDPAGA,CTB_CE.NVENCPAGA, v_npermplano PARTIDA,
                                          INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CBENETITU,CLEI_PLAN,CMODAPLAN,
                                                                                         CNATUTITU,CCOBEPLAN,NULL,
                                                                                         ' ',NNUMETITU,NNUMEPAGA,1,1, 0,TIPO_PESSOA,0,' ',DPAGAPAGA,DCREDPAGA) CONTRA_PARTIDA,
                                          (NPERMNOTAF *-1) VALOR,  SUBSTR(FUN_CONTRATO_POOL_DE_RISCO(CTB_CE.NNUMETITU,CTB_CE.COMPETENCIA_BASE),1,1) POOL_DE_RISCO, DCANCPAGA, CCTB_CONGE, NNUMETITU,DINATPAGA
                                     FROM CTB_CE
                                    WHERE COMPETENCIA_BASE BETWEEN p_DataInicio AND LAST_DAY(p_DataInicio) AND (DCANCPAGA IS NULL OR DCANCPAGA >= DINICPAGA) AND (DINATPAGA IS NULL OR DINATPAGA >= DINICPAGA)
                                      AND CCTB_CONGE = 'S'
                                      AND CCTB_LOPG = 'S'
                                      AND NPERMNOTAF <> 0
                                      AND (p_cceconf NOT IN('8','9','10') OR NOT EXISTS (SELECT NNUMENOTAF FROM HSSIPAGA WHERE NNUMENOTAF = CTB_CE.NNUMENOTAF))
                                    UNION ALL
                                   SELECT TITULAR, DCONTTITU, DVIGETITU, CTB_CE.DVENCPAGA, TO_NUMBER(NULL) ID_USUARIO, CTB_CE.NDOCUPAGA, CTB_CE.NNUMEPAGA, CTB_CE.DGERAPAGA, DINICPAGA DATA_INICIAL, DFINAPAGA DATA_FINAL, CCODITITU,CMODAPLAN,CBENETITU,CNATUTITU,CCOBEPLAN,CLEI_PLAN,
                                          COMPETENCIA_BASE, 2, 'DESCONTO' DESCRICAO, CTB_CE.NVMENPAGA,CTB_CE.NNUMEPLAN,CTB_CE.DCREDPAGA,CTB_CE.NVENCPAGA, v_ndesrplano PARTIDA,
                                          INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CBENETITU,CLEI_PLAN,CMODAPLAN,
                                                                                         CNATUTITU,CCOBEPLAN,NULL,
                                                                                         ' ',NNUMETITU,NNUMEPAGA,1,1, 0,TIPO_PESSOA,0,' ',DPAGAPAGA,DCREDPAGA) CONTRA_PARTIDA,
                                          (NDESCNOTAF *-1) VALOR ,  SUBSTR(FUN_CONTRATO_POOL_DE_RISCO(CTB_CE.NNUMETITU,CTB_CE.COMPETENCIA_BASE),1,1) POOL_DE_RISCO, DCANCPAGA, CCTB_CONGE, NNUMETITU,DINATPAGA
                                     FROM CTB_CE
                                    WHERE COMPETENCIA_BASE BETWEEN p_DataInicio AND LAST_DAY(p_DataInicio) AND (DCANCPAGA IS NULL OR DCANCPAGA >= DINICPAGA) AND (DINATPAGA IS NULL OR DINATPAGA >= DINICPAGA)
                                      AND CCTB_CONGE = 'S'
                                      AND CCTB_LOPG = 'S'
                                      AND NDESCNOTAF <> 0
                                      AND (p_cceconf NOT IN('8','9','10') OR NOT EXISTS (SELECT NNUMENOTAF FROM HSSIPAGA WHERE NNUMENOTAF = CTB_CE.NNUMENOTAF))
                                    UNION ALL
                                   SELECT SUBSTR(NOME_TITULAR_BOLETO(HSSPAGA.NNUMEPAGA),1,60) TITULAR, HSSTITU.DCONTTITU, HSSTITU.DVIGETITU,
                                          HSSPAGA.DVENCPAGA, TO_NUMBER(NULL) ID_USUARIO, HSSPAGA.NDOCUPAGA, HSSIPAGA.NNUMEPAGA, HSSPAGA.DGERAPAGA,
                                          HSSPAGA.DINICPAGA, HSSPAGA.DFINAPAGA, HSSTITU.CCODITITU, CMODAIPAGA,CBENEIPAGA,CNATTIPAGA,CCOBEIPAGA,CLEI_IPAGA,HSSIPAGA.DDATAIPAGA, 99, CIMPOIPAGA DESCRICAO, NVMENPAGA,HSSPLAN.NNUMEPLAN,DCREDPAGA,NVENCPAGA,
                                          INTEGRA_CTB_PLANO.FUN_CONTA_IMPOSTO_MENS(HSSIPAGA.CIMPOIPAGA,HSSIPAGA.DDATAIPAGA),
                                          INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(HSSIPAGA.CBENEIPAGA, HSSIPAGA.CLEI_IPAGA,HSSIPAGA.CMODAIPAGA, HSSIPAGA.CNATTIPAGA,
                                                                                       HSSIPAGA.CCOBEIPAGA, HSSIPAGA.CREDEIPAGA, HSSIPAGA.CTPDEIPAGA, HSSIPAGA.NNUMETITU,
                                                                                       HSSPAGA.NNUMEPAGA,1, HSSIPAGA.NSEQUIPAGA, HSSIPAGA.NIDITIPAGA, HSSIPAGA.CTPESIPAGA,
                                                                                       HSSIPAGA.NVALOIPAGA, HSSIPAGA.CDESPIPAGA, HSSPAGA.DPAGAPAGA, HSSPAGA.DCREDPAGA),
                                          (HSSIPAGA.NVALOIPAGA *-1) VALOR,  SUBSTR(FUN_CONTRATO_POOL_DE_RISCO(HSSIPAGA.NNUMETITU,HSSIPAGA.DDATAIPAGA),1,1) POOL_DE_RISCO, HSSPAGA.DCANCPAGA, CCTB_CONGE, HSSIPAGA.NNUMETITU,DINATPAGA
                                     FROM HSSIPAGA, HSSPAGA, HSSTITU, HSSCONGE, HSSLOPG, HSSPLAN
                                    WHERE HSSIPAGA.NNUMEPAGA = HSSPAGA.NNUMEPAGA
                                      AND HSSIPAGA.NNUMETITU = HSSTITU.NNUMETITU
                                      AND HSSTITU.NNUMECONGE = HSSCONGE.NNUMECONGE
                                      AND HSSPAGA.NNUMELOPG  = HSSLOPG.NNUMELOPG
                                      AND HSSTITU.NNUMEPLAN  = HSSPLAN.NNUMEPLAN
                                      AND HSSIPAGA.DDATAIPAGA BETWEEN p_DataInicio AND LAST_DAY(p_DataInicio) AND (DCANCPAGA IS NULL OR DCANCPAGA >= DINICPAGA) AND (DINATPAGA IS NULL OR DINATPAGA >= DINICPAGA)
                                      AND HSSCONGE.CCTB_CONGE = 'S'
                                      AND HSSLOPG.CCTB_LOPG = 'S'
                                      AND p_cceconf IN('8','9','10')
                                  )
                         )
                  GROUP BY TITULAR, DCONTTITU, DVIGETITU, DVENCPAGA, ID_USUARIO, NDOCUPAGA, NNUMEPAGA, DGERAPAGA, DATA_INICIAL, DATA_FINAL, CCODITITU, CMODAPLAN, CBENETITU, CNATUTITU,CCOBEPLAN,CLEI_PLAN,
                           COMPETENCIA_BASE_RN314, SEQUENCIA,DESCRICAO,NVMENPAGA,NNUMEPLAN,DCREDPAGA,NVENCPAGA,
                           PARTIDA,
                           CONTRA_PARTIDA,
                           POOL_DE_RISCO, DCANCPAGA, CCTB_CONGE, NNUMETITU,DINATPAGA
                  ORDER BY 1, 2, 3, 4, 5
                ) loop

        if reg.CCTB_CONGE = 'S' then
          v_dados.TITULAR                := reg.TITULAR;
          v_dados.CCODITITU              := reg.CCODITITU;
          v_dados.NNUMETITU              := reg.NNUMETITU;
          v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
          v_dados.SEQUENCIA              := reg.SEQUENCIA;
          v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
          v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
          v_dados.CBENETITU              := reg.CBENETITU;
          v_dados.CNATUTITU              := reg.CNATUTITU;
          v_dados.CMODAPLAN              := reg.CMODAPLAN;
          v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
          v_dados.DATA_FINAL             := reg.DATA_FINAL;
          v_dados.DESCRICAO              := reg.DESCRICAO;
          v_dados.COMPETENCIA_BASE_RN314 := reg.COMPETENCIA_BASE_RN314;
          v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
          v_dados.DCANCPAGA              := reg.DCANCPAGA;
          v_dados.DINATPAGA              := reg.DINATPAGA;
          v_dados.DGERAPAGA              := reg.DGERAPAGA;
          v_dados.DVENCPAGA              := reg.DVENCPAGA;
          v_dados.DCONTTITU              := reg.DCONTTITU;
          v_dados.DCREDPAGA              := reg.DCREDPAGA;
          v_dados.DVIGETITU              := reg.DVIGETITU;
          v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
          v_dados.NNUMEUSUA              := reg.ID_USUARIO;
          v_dados.ID_USUARIO             := reg.ID_USUARIO;
          v_dados.NVENCPAGA              := reg.NVENCPAGA;
          v_dados.NVMENPAGA              := reg.NVMENPAGA;
          v_dados.POOL_DE_RISCO          := reg.POOL_DE_RISCO;
          v_dados.VALOR                  := round(reg.VALOR,2);

          if ((reg.VALOR >= 0) or (reg.SEQUENCIA = 99)) then
            v_dados.PARTIDA          := REG.PARTIDA;
            v_dados.CONTRA_PARTIDA   := REG.CONTRA_PARTIDA;
          else
            v_dados.PARTIDA          := REG.CONTRA_PARTIDA;
            v_dados.CONTRA_PARTIDA   := REG.PARTIDA;
          end if;

          pipe row (v_dados);
        end if;
      end loop;
    elsif p_Quadro = '7' and p_tipo = 'A' then
      for reg in (SELECT CE.NDOCUPAGA, CE.NNUMEPAGA, CE.NNUMETITU, CE.NNUMEUSUA, CE.NNUMESETOR, SUBSTR(NOME_TITULAR_BOLETO(CE.NNUMEPAGA),1,60) TITULAR, DCONTTITU, DVIGETITU, CE.DVENCPAGA, CE.DGERAPAGA, DATA_INICIAL, DATA_FINAL, SUBSTR(RETORNA_CODIGO_CONTRATO(NNUMETITU),1,16) CCODITITU,CE.CMODAPLAN, CE.CBENETITU,CE.CNATUTITU,CE.CCOBEPLAN,CE.CLEI_PLAN,
                         COMPETENCIA_BASE, CE.SEQUENCIA, CE.NVMENPAGA,CE.NVENCPAGA,CE.NNUMEPLAN,CE.DCREDPAGA,CE.DESCRICAO,
                         INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                      CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                      CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,5,CE.SEQUENCIA, CE.ID,CE.TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,SYSDATE,FORMA_PAGAMENTO,ID_CONTA) PARTIDA,
                         INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                      CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                      CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,3,CE.SEQUENCIA, CE.ID,CE.TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,SYSDATE,FORMA_PAGAMENTO,ID_CONTA) CONTRA_PARTIDA,
                         SUM(valor - PKG_REG_AUXILIARES.FUN_VALOR_DEVOLUCAO(CE.NNUMEPAGA,CE.ID_USUARIO,CE.DATA_INICIAL,CE.CTIPODUSPG,p_DataFim,1)) VALOR, CE.ID_USUARIO, POOL_DE_RISCO,CONTABILIZA CCTB_CONGE,DINATPAGA,DCANCPAGA
                    FROM TMP_CTB_CE_COMPOSICAO_Q15 CE
                   WHERE DATA_INICIAL BETWEEN p_DataInicio AND p_DataFim
                     AND VALOR <> 0
                     AND CONTABILIZA = 'S'
                     AND (CE.DCANCPAGA IS NULL OR CE.DCANCPAGA >= DATA_INICIAL) AND (CE.DINATPAGA IS NULL OR CE.DINATPAGA >= DATA_INICIAL)
                     AND SEQUENCIA = 1
                   GROUP BY CE.NDOCUPAGA, CE.NNUMEPAGA, CE.NNUMETITU, CE.NNUMEUSUA, CE.NNUMESETOR, RETORNA_CODIGO_CONTRATO(CE.NNUMETITU), DCONTTITU, DVIGETITU, CE.DVENCPAGA, CE.DGERAPAGA, DATA_INICIAL, DATA_FINAL, SUBSTR(RETORNA_CODIGO_CONTRATO(NNUMETITU),1,16), CE.CMODAPLAN, CE.CBENETITU,CE.CNATUTITU,CE.CCOBEPLAN,CE.CLEI_PLAN,
                         COMPETENCIA_BASE, CE.SEQUENCIA, CE.NVMENPAGA,CE.NVENCPAGA,CE.NNUMEPLAN,CE.DCREDPAGA,CE.DESCRICAO,
                         INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                      CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                      CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,5,CE.SEQUENCIA, CE.ID,CE.TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,SYSDATE,FORMA_PAGAMENTO,ID_CONTA),
                         INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                      CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                      CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,3,CE.SEQUENCIA, CE.ID,CE.TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,SYSDATE,FORMA_PAGAMENTO,ID_CONTA),
                         CE.ID_USUARIO, POOL_DE_RISCO, CONTABILIZA,DINATPAGA,DCANCPAGA
                   ORDER BY TITULAR,DCONTTITU,DVIGETITU,DVENCPAGA,ID_USUARIO
                )loop

        if reg.CCTB_CONGE = 'S' then
          v_dados.TITULAR                := reg.TITULAR;
          v_dados.CCODITITU              := reg.CCODITITU;
          v_dados.NNUMETITU              := reg.NNUMETITU;
          v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
          v_dados.SEQUENCIA              := reg.SEQUENCIA;
          v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
          v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
          v_dados.CBENETITU              := reg.CBENETITU;
          v_dados.CNATUTITU              := reg.CNATUTITU;
          v_dados.CMODAPLAN              := reg.CMODAPLAN;
          v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
          v_dados.DATA_FINAL             := reg.DATA_FINAL;
          v_dados.DESCRICAO              := reg.DESCRICAO;
          v_dados.COMPETENCIA_BASE       := reg.COMPETENCIA_BASE;
          v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
          v_dados.DCANCPAGA              := reg.DCANCPAGA;
          v_dados.DINATPAGA              := reg.DINATPAGA;
          v_dados.DGERAPAGA              := reg.DGERAPAGA;
          v_dados.DVENCPAGA              := reg.DVENCPAGA;
          v_dados.DCONTTITU              := reg.DCONTTITU;
          v_dados.DCREDPAGA              := reg.DCREDPAGA;
          v_dados.DVIGETITU              := reg.DVIGETITU;
          v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
          v_dados.NNUMEUSUA              := reg.ID_USUARIO;
          v_dados.ID_USUARIO             := reg.ID_USUARIO;
          v_dados.NVENCPAGA              := reg.NVENCPAGA;
          v_dados.NVMENPAGA              := reg.NVMENPAGA;
          v_dados.POOL_DE_RISCO          := reg.POOL_DE_RISCO;
          v_dados.VALOR                  := round(reg.VALOR,2);
          v_dados.PARTIDA                := REG.PARTIDA;
          v_dados.CONTRA_PARTIDA         := REG.CONTRA_PARTIDA;

          pipe row (v_dados);
        end if;

      end loop;
    elsif p_Quadro = '8' and p_tipo = 'A' then
      for reg in (SELECT TITULAR, DCONTTITU, DVIGETITU, DVENCPAGA, NDOCUPAGA, DGERAPAGA, DATA_INICIAL, DATA_FINAL, CCODITITU, ORDEM, CMODAPLAN, CBENETITU, CNATUTITU, CCOBEPLAN, CLEI_PLAN,
                         COMPETENCIA_BASE, SEQUENCIA, NNUMEPAGA, NVMENPAGA, NVENCPAGA, DESCRICAO, NNUMEPLAN, DCREDPAGA, DCANCPAGA,
                         PARTIDA,
                         CONTRA_PARTIDA,
                         SUM(VALOR) VALOR, ID_USUARIO, POOL_DE_RISCO, ID_CONTA, CCTB_CONGE,NNUMETITU
                    FROM(SELECT TITULAR, DCONTTITU, DVIGETITU, DVENCPAGA, NDOCUPAGA, DGERAPAGA, DATA_INICIAL, DATA_FINAL, CCODITITU, ORDEM, CMODAPLAN, CBENETITU, CNATUTITU, CCOBEPLAN, CLEI_PLAN,
                                COMPETENCIA_BASE, SEQUENCIA, NNUMEPAGA, NVMENPAGA, NVENCPAGA, DESCRICAO, NNUMEPLAN, DCREDPAGA, DCANCPAGA,
                               (CASE WHEN VALOR < 0 THEN CONTRA_PARTIDA ELSE PARTIDA END) PARTIDA,
                               (CASE WHEN VALOR < 0 THEN PARTIDA ELSE CONTRA_PARTIDA END) CONTRA_PARTIDA,
                                VALOR, ID_USUARIO, POOL_DE_RISCO, ID_CONTA, CCTB_CONGE,NNUMETITU
                           FROM(SELECT SUBSTR(NOME_TITULAR_BOLETO(CE.NNUMEPAGA),1,60) TITULAR, DCONTTITU, DVIGETITU, CE.DVENCPAGA, CE.NDOCUPAGA, CE.DGERAPAGA, DATA_INICIAL, DATA_FINAL, SUBSTR(RETORNA_CODIGO_CONTRATO(NNUMETITU),1,16) CCODITITU, 1 ORDEM,CE.CMODAPLAN, CE.CBENETITU,CE.CNATUTITU,CE.CCOBEPLAN,CE.CLEI_PLAN,
                                       COMPETENCIA_BASE, CE.SEQUENCIA, CE.NNUMEPAGA,CE.NVMENPAGA,CE.NVENCPAGA,CE.DESCRICAO,CE.NNUMEPLAN,CE.DCREDPAGA,CE.DCANCPAGA,
                                       INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                                    CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                                    CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,4,CE.SEQUENCIA, CE.ID,CE.TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,SYSDATE,FORMA_PAGAMENTO,ID_CONTA) PARTIDA,
                                       INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                                    CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                                    CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,1,CE.SEQUENCIA, CE.ID,CE.TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,SYSDATE,FORMA_PAGAMENTO,ID_CONTA) CONTRA_PARTIDA,
                                       VALOR, ID_USUARIO, POOL_DE_RISCO, TO_NUMBER(NULL) ID_CONTA,CONTABILIZA CCTB_CONGE,CE.NNUMETITU
                                  FROM TMP_CTB_CE_COMPOSICAO_Q15 CE
                                 WHERE DCANCPAGA >= DATA_INICIAL
                                   AND CONTABILIZA = 'S'
                                   AND VALOR <> 0
                                 UNION ALL
                                SELECT SUBSTR(NOME_TITULAR_BOLETO(CE.NNUMEPAGA),1,60) TITULAR, DCONTTITU, DVIGETITU, CE.DVENCPAGA, CE.NDOCUPAGA, CE.DGERAPAGA, DATA_INICIAL, DATA_FINAL, SUBSTR(RETORNA_CODIGO_CONTRATO(NNUMETITU),1,16) CCODITITU, 1 ORDEM,CE.CMODAPLAN, CE.CBENETITU,CE.CNATUTITU,CE.CCOBEPLAN,CE.CLEI_PLAN,
                                       DCANCPAGA, CE.SEQUENCIA, CE.NNUMEPAGA,CE.NVMENPAGA,CE.NVENCPAGA,CE.DESCRICAO,CE.NNUMEPLAN,CE.DCREDPAGA,CE.DCANCPAGA,
                                       INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                                    CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                                    CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,5,CE.SEQUENCIA,
                                                                                    CE.ID,CE.TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,SYSDATE,FORMA_PAGAMENTO,ID_CONTA) PARTIDA,
                                       INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                                    CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                                    CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,1,CE.SEQUENCIA,
                                                                                    CE.ID,CE.TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,SYSDATE,FORMA_PAGAMENTO,ID_CONTA) CONTRA_PARTIDA,
                                       VALOR, TO_NUMBER(NULL) ID_USUARIO, POOL_DE_RISCO, TO_NUMBER(NULL) ID_CONTA,CONTABILIZA CCTB_CONGE,CE.NNUMETITU
                                  FROM TMP_CTB_CE_COMPOSICAO_Q15 CE
                                 WHERE DCANCPAGA <= DATA_INICIAL
                                   AND CONTABILIZA = 'S'
                                   AND TO_CHAR(DATA_FINAL,'MM/YYYY') <> TO_CHAR(p_DataInicio,'MM/YYYY') AND DCANCPAGA >= CE.COMPETENCIA_BASE_RN314
                                   AND VALOR <> 0
                                   AND p_cceconf IN('8','9','10')
                                 UNION ALL
                                SELECT TITULAR, DCONTTITU, DVIGETITU, CTB_CE.DVENCPAGA, CTB_CE.NDOCUPAGA, CTB_CE.DGERAPAGA, DINICPAGA, DFINAPAGA, CCODITITU, 99 ORDEM,CMODAPLAN,CBENETITU,CNATUTITU,CCOBEPLAN,CLEI_PLAN,
                                       DCANCPAGA, TO_NUMBER(NULL) SEQUENCIA, CTB_CE.NNUMEPAGA,CTB_CE.NVMENPAGA,CTB_CE.NVENCPAGA,'IR' DESCRICAO,CTB_CE.NNUMEPLAN,CTB_CE.DCREDPAGA,CTB_CE.DCANCPAGA,
                                       INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CBENETITU,CLEI_PLAN,CMODAPLAN,CNATUTITU,CCOBEPLAN,NULL,
                                                                                    ' ',NNUMETITU,NNUMEPAGA,1,1, 0,TIPO_PESSOA,0,' ',DPAGAPAGA,DCREDPAGA) PARTIDA,
                                       v_nirspplano CONTRA_PARTIDA,
                                       (NIR__NOTAF *-1) VALOR , TO_NUMBER(NULL) ID_USUARIO, SUBSTR(FUN_CONTRATO_POOL_DE_RISCO(CTB_CE.NNUMETITU,CTB_CE.COMPETENCIA_BASE),1,1) POOL_DE_RISCO, TO_NUMBER(NULL) ID_CONTA,CCTB_CONGE,CTB_CE.NNUMETITU
                                  FROM CTB_CE
                                 WHERE DCANCPAGA BETWEEN p_DataInicio AND p_DataFim AND DCANCPAGA >= DINICPAGA
                                   AND CCTB_CONGE = 'S'
                                   AND CCTB_LOPG = 'S'
                                   AND NIR__NOTAF <> 0
                                   AND (p_cceconf NOT IN('8','9','10') OR NOT EXISTS (SELECT NNUMENOTAF FROM HSSIPAGA WHERE NNUMENOTAF = CTB_CE.NNUMENOTAF))
                                 UNION ALL
                                SELECT TITULAR, DCONTTITU, DVIGETITU, CTB_CE.DVENCPAGA, CTB_CE.NDOCUPAGA, CTB_CE.DGERAPAGA, DINICPAGA, DFINAPAGA, CCODITITU, 99 ORDEM,CMODAPLAN,CBENETITU,CNATUTITU,CCOBEPLAN,CLEI_PLAN,
                                       DCANCPAGA,TO_NUMBER(NULL) SEQUENCIA, CTB_CE.NNUMEPAGA,CTB_CE.NVMENPAGA,CTB_CE.NVENCPAGA,'ISS' DESCRICAO,CTB_CE.NNUMEPLAN,CTB_CE.DCREDPAGA,CTB_CE.DCANCPAGA,
                                       INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CBENETITU,CLEI_PLAN,CMODAPLAN,CNATUTITU,CCOBEPLAN,NULL,
                                                                                    ' ',NNUMETITU,NNUMEPAGA,1,1, 0,TIPO_PESSOA,0,' ',DPAGAPAGA,DCREDPAGA) PARTIDA,
                                       v_niss_plano CONTRA_PARTIDA,
                                       (NISSQNOTAF *-1) VALOR , TO_NUMBER(NULL) ID_USUARIO, SUBSTR(FUN_CONTRATO_POOL_DE_RISCO(CTB_CE.NNUMETITU,CTB_CE.COMPETENCIA_BASE),1,1) POOL_DE_RISCO, TO_NUMBER(NULL) ID_CONTA,CCTB_CONGE,CTB_CE.NNUMETITU
                                  FROM CTB_CE
                                 WHERE DCANCPAGA BETWEEN p_DataInicio AND p_DataFim AND DCANCPAGA >= DINICPAGA
                                   AND CCTB_CONGE = 'S'
                                   AND CCTB_LOPG = 'S'
                                   AND NISSQNOTAF <> 0
                                   AND (p_cceconf NOT IN('8','9','10') OR NOT EXISTS (SELECT NNUMENOTAF FROM HSSIPAGA WHERE NNUMENOTAF = CTB_CE.NNUMENOTAF))
                                 UNION ALL
                                SELECT TITULAR, DCONTTITU, DVIGETITU, CTB_CE.DVENCPAGA, CTB_CE.NDOCUPAGA, CTB_CE.DGERAPAGA, DINICPAGA, DFINAPAGA, CCODITITU, 99 ORDEM,CMODAPLAN,CBENETITU,CNATUTITU,CCOBEPLAN,CLEI_PLAN,
                                       DCANCPAGA, TO_NUMBER(NULL) SEQUENCIA,CTB_CE.NNUMEPAGA,CTB_CE.NVMENPAGA,CTB_CE.NVENCPAGA,'INSS' DESCRICAO,CTB_CE.NNUMEPLAN,CTB_CE.DCREDPAGA,CTB_CE.DCANCPAGA,
                                       INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CBENETITU,CLEI_PLAN,CMODAPLAN,CNATUTITU,CCOBEPLAN,NULL,
                                                                                      ' ',NNUMETITU,NNUMEPAGA,1,1, 0,TIPO_PESSOA,0,' ',DPAGAPAGA,DCREDPAGA) PARTIDA,
                                       v_ninnfplano CONTRA_PARTIDA,
                                       (NINSSNOTAF *-1) VALOR , TO_NUMBER(NULL) ID_USUARIO, SUBSTR(FUN_CONTRATO_POOL_DE_RISCO(CTB_CE.NNUMETITU,CTB_CE.COMPETENCIA_BASE),1,1) POOL_DE_RISCO, TO_NUMBER(NULL) ID_CONTA,CCTB_CONGE,CTB_CE.NNUMETITU
                                  FROM CTB_CE
                                 WHERE DCANCPAGA BETWEEN p_DataInicio AND p_DataFim AND DCANCPAGA >= DINICPAGA
                                   AND CCTB_CONGE = 'S'
                                   AND CCTB_LOPG = 'S'
                                   AND NINSSNOTAF <> 0
                                   AND (p_cceconf NOT IN('8','9','10') OR NOT EXISTS (SELECT NNUMENOTAF FROM HSSIPAGA WHERE NNUMENOTAF = CTB_CE.NNUMENOTAF))
                                 UNION ALL
                                SELECT TITULAR, DCONTTITU, DVIGETITU, CTB_CE.DVENCPAGA, CTB_CE.NDOCUPAGA, CTB_CE.DGERAPAGA, DINICPAGA, DFINAPAGA, CCODITITU, 99 ORDEM,CMODAPLAN,CBENETITU,CNATUTITU,CCOBEPLAN,CLEI_PLAN,
                                       DCANCPAGA, TO_NUMBER(NULL) SEQUENCIA, CTB_CE.NNUMEPAGA,CTB_CE.NVMENPAGA,CTB_CE.NVENCPAGA,'PIS' DESCRICAO,CTB_CE.NNUMEPLAN,CTB_CE.DCREDPAGA,CTB_CE.DCANCPAGA,
                                       INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CBENETITU,CLEI_PLAN,CMODAPLAN,CNATUTITU,CCOBEPLAN,NULL,
                                                                                    ' ',NNUMETITU,NNUMEPAGA,1,1, 0,TIPO_PESSOA,0,' ',DPAGAPAGA,DCREDPAGA) PARTIDA,
                                       v_npis_plano CONTRA_PARTIDA,
                                       (NPIS_NOTAF *-1) VALOR, TO_NUMBER(NULL) ID_USUARIO, SUBSTR(FUN_CONTRATO_POOL_DE_RISCO(CTB_CE.NNUMETITU,CTB_CE.COMPETENCIA_BASE),1,1) POOL_DE_RISCO, TO_NUMBER(NULL) ID_CONTA,CCTB_CONGE,CTB_CE.NNUMETITU
                                  FROM CTB_CE
                                 WHERE DCANCPAGA BETWEEN p_DataInicio AND p_DataFim AND DCANCPAGA >= DINICPAGA
                                   AND CCTB_CONGE = 'S'
                                   AND CCTB_LOPG = 'S'
                                   AND NPIS_NOTAF <> 0
                                   AND (p_cceconf NOT IN('8','9','10') OR NOT EXISTS (SELECT NNUMENOTAF FROM HSSIPAGA WHERE NNUMENOTAF = CTB_CE.NNUMENOTAF))
                                 UNION ALL
                                SELECT TITULAR, DCONTTITU, DVIGETITU, CTB_CE.DVENCPAGA, CTB_CE.NDOCUPAGA, CTB_CE.DGERAPAGA, DINICPAGA, DFINAPAGA, CCODITITU, 99 ORDEM,CMODAPLAN,CBENETITU,CNATUTITU,CCOBEPLAN,CLEI_PLAN,
                                       DCANCPAGA, TO_NUMBER(NULL) SEQUENCIA, CTB_CE.NNUMEPAGA,CTB_CE.NVMENPAGA,CTB_CE.NVENCPAGA,'COFINS'  DESCRICAO,CTB_CE.NNUMEPLAN,CTB_CE.DCREDPAGA,CTB_CE.DCANCPAGA,
                                       INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CBENETITU,CLEI_PLAN,CMODAPLAN,CNATUTITU,CCOBEPLAN,NULL,
                                                                                      ' ',NNUMETITU,NNUMEPAGA,1,1, 0,TIPO_PESSOA,0,' ',DPAGAPAGA,DCREDPAGA) PARTIDA,
                                       v_ncofiplano CONTRA_PARTIDA,
                                       (NCOFINOTAF *-1) VALOR, TO_NUMBER(NULL) ID_USUARIO, SUBSTR(FUN_CONTRATO_POOL_DE_RISCO(CTB_CE.NNUMETITU,CTB_CE.COMPETENCIA_BASE),1,1) POOL_DE_RISCO, TO_NUMBER(NULL) ID_CONTA,CCTB_CONGE,CTB_CE.NNUMETITU
                                  FROM CTB_CE
                                 WHERE DCANCPAGA BETWEEN p_DataInicio AND p_DataFim AND DCANCPAGA >= DINICPAGA
                                   AND CCTB_CONGE = 'S'
                                   AND CCTB_LOPG = 'S'
                                   AND NCOFINOTAF <> 0
                                   AND (p_cceconf NOT IN('8','9','10') OR NOT EXISTS (SELECT NNUMENOTAF FROM HSSIPAGA WHERE NNUMENOTAF = CTB_CE.NNUMENOTAF))
                                 UNION ALL
                                SELECT TITULAR, DCONTTITU, DVIGETITU, CTB_CE.DVENCPAGA, CTB_CE.NDOCUPAGA, CTB_CE.DGERAPAGA, DINICPAGA, DFINAPAGA, CCODITITU, 99 ORDEM,CMODAPLAN,CBENETITU,CNATUTITU,CCOBEPLAN,CLEI_PLAN,
                                       DCANCPAGA, TO_NUMBER(NULL) SEQUENCIA, CTB_CE.NNUMEPAGA,CTB_CE.NVMENPAGA,CTB_CE.NVENCPAGA,'CSLL' DESCRICAO,CTB_CE.NNUMEPLAN,CTB_CE.DCREDPAGA,CTB_CE.DCANCPAGA,
                                       INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CBENETITU,CLEI_PLAN,CMODAPLAN,CNATUTITU,CCOBEPLAN,NULL,
                                                                                      ' ',NNUMETITU,NNUMEPAGA,1,1, 0,TIPO_PESSOA,0,' ',DPAGAPAGA,DCREDPAGA) PARTIDA,
                                       v_ncsllplano CONTRA_PARTIDA,
                                       (NCSLLNOTAF *-1) VALOR, TO_NUMBER(NULL) ID_USUARIO, SUBSTR(FUN_CONTRATO_POOL_DE_RISCO(CTB_CE.NNUMETITU,CTB_CE.COMPETENCIA_BASE),1,1), TO_NUMBER(NULL) ID_CONTA,CCTB_CONGE,CTB_CE.NNUMETITU
                                  FROM CTB_CE
                                 WHERE DCANCPAGA BETWEEN p_DataInicio AND p_DataFim AND DCANCPAGA >= DINICPAGA
                                   AND CCTB_CONGE = 'S'
                                   AND CCTB_LOPG = 'S'
                                   AND NCSLLNOTAF <> 0
                                   AND (p_cceconf NOT IN('8','9','10') OR NOT EXISTS (SELECT NNUMENOTAF FROM HSSIPAGA WHERE NNUMENOTAF = CTB_CE.NNUMENOTAF))
                                 UNION ALL
                                SELECT TITULAR, DCONTTITU, DVIGETITU, CTB_CE.DVENCPAGA, CTB_CE.NDOCUPAGA, CTB_CE.DGERAPAGA, DINICPAGA, DFINAPAGA, CCODITITU, 2 ORDEM,CMODAPLAN,CBENETITU,CNATUTITU,CCOBEPLAN,CLEI_PLAN,
                                       DCANCPAGA, TO_NUMBER(NULL) SEQUENCIA, CTB_CE.NNUMEPAGA,CTB_CE.NVMENPAGA,CTB_CE.NVENCPAGA,'PERMUTA' DESCRICAO,CTB_CE.NNUMEPLAN,CTB_CE.DCREDPAGA,CTB_CE.DCANCPAGA,
                                       INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CBENETITU,CLEI_PLAN,CMODAPLAN,CNATUTITU,CCOBEPLAN,NULL,
                                                                                      ' ',NNUMETITU,NNUMEPAGA,1,1, 0,TIPO_PESSOA,0,' ',DPAGAPAGA,DCREDPAGA) PARTIDA,
                                       v_npermplano CONTRA_PARTIDA,
                                       (NPERMNOTAF *-1) VALOR , TO_NUMBER(NULL) ID_USUARIO, SUBSTR(FUN_CONTRATO_POOL_DE_RISCO(CTB_CE.NNUMETITU,CTB_CE.COMPETENCIA_BASE),1,1) POOL_DE_RISCO, TO_NUMBER(NULL) ID_CONTA,CCTB_CONGE,CTB_CE.NNUMETITU
                                  FROM CTB_CE
                                 WHERE DCANCPAGA BETWEEN p_DataInicio AND p_DataFim AND DCANCPAGA >= DINICPAGA
                                   AND CCTB_CONGE = 'S'
                                   AND CCTB_LOPG = 'S'
                                   AND NPERMNOTAF <> 0
                                   AND (p_cceconf NOT IN('8','9','10') OR NOT EXISTS (SELECT NNUMENOTAF FROM HSSIPAGA WHERE NNUMENOTAF = CTB_CE.NNUMENOTAF))
                                 UNION ALL
                                SELECT TITULAR, DCONTTITU, DVIGETITU, CTB_CE.DVENCPAGA, CTB_CE.NDOCUPAGA, CTB_CE.DGERAPAGA, DINICPAGA, DFINAPAGA, CCODITITU, 2 ORDEM,CMODAPLAN,CBENETITU,CNATUTITU,CCOBEPLAN,CLEI_PLAN,
                                       DCANCPAGA, TO_NUMBER(NULL) SEQUENCIA, CTB_CE.NNUMEPAGA,CTB_CE.NVMENPAGA,CTB_CE.NVENCPAGA,'DESCONTO' DESCRICAO,CTB_CE.NNUMEPLAN,CTB_CE.DCREDPAGA,CTB_CE.DCANCPAGA,
                                       INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CBENETITU,CLEI_PLAN,CMODAPLAN,CNATUTITU,CCOBEPLAN,NULL,
                                                                                      ' ',NNUMETITU,NNUMEPAGA,1,1, 0,TIPO_PESSOA,0,' ',DPAGAPAGA,DCREDPAGA) PARTIDA,
                                       v_ndesrplano CONTRA_PARTIDA,
                                       (NDESCNOTAF *-1) VALOR , TO_NUMBER(NULL) ID_USUARIO, SUBSTR(FUN_CONTRATO_POOL_DE_RISCO(CTB_CE.NNUMETITU,CTB_CE.COMPETENCIA_BASE),1,1) POOL_DE_RISCO, TO_NUMBER(NULL) ID_CONTA,CCTB_CONGE,CTB_CE.NNUMETITU
                                  FROM CTB_CE
                                 WHERE DCANCPAGA BETWEEN p_DataInicio AND p_DataFim AND DCANCPAGA >= DINICPAGA
                                   AND CCTB_CONGE = 'S'
                                   AND CCTB_LOPG = 'S'
                                   AND NDESCNOTAF <> 0
                                   AND (p_cceconf NOT IN('8','9','10') OR NOT EXISTS (SELECT NNUMENOTAF FROM HSSIPAGA WHERE NNUMENOTAF = CTB_CE.NNUMENOTAF))
                                 UNION ALL
                                SELECT SUBSTR(NOME_TITULAR_BOLETO(HSSPAGA.NNUMEPAGA),1,60) TITULAR, HSSTITU.DCONTTITU, HSSTITU.DVIGETITU, HSSPAGA.DVENCPAGA,
                                       HSSPAGA.NDOCUPAGA, HSSPAGA.DGERAPAGA, HSSPAGA.DINICPAGA, HSSPAGA.DFINAPAGA, HSSTITU.CCODITITU, 99 ORDEM,CMODAIPAGA,CBENEIPAGA,CNATTIPAGA,CCOBEIPAGA,CLEI_IPAGA,
                                       HSSIPAGA.DDATAIPAGA,TO_NUMBER(NULL) SEQUENCIA, HSSPAGA.NNUMEPAGA,NVMENPAGA,NVENCPAGA, HSSIPAGA.CIMPOIPAGA DESCRICAO,HSSPLAN.NNUMEPLAN,DCREDPAGA,DCANCPAGA,
                                       INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(HSSIPAGA.CBENEIPAGA, HSSIPAGA.CLEI_IPAGA,HSSIPAGA.CMODAIPAGA, HSSIPAGA.CNATTIPAGA,
                                                                                    HSSIPAGA.CCOBEIPAGA, HSSIPAGA.CREDEIPAGA, HSSIPAGA.CTPDEIPAGA, HSSIPAGA.NNUMETITU,
                                                                                    HSSPAGA.NNUMEPAGA,1, HSSIPAGA.NSEQUIPAGA, HSSIPAGA.NIDITIPAGA, HSSIPAGA.CTPESIPAGA,
                                                                                    HSSIPAGA.NVALOIPAGA, HSSIPAGA.CDESPIPAGA, HSSPAGA.DPAGAPAGA, HSSPAGA.DCREDPAGA) PARTIDA,
                                       INTEGRA_CTB_PLANO.FUN_CONTA_IMPOSTO_MENS(HSSIPAGA.CIMPOIPAGA,HSSIPAGA.DDATAIPAGA) CONTRA_PARTIDA,
                                       (HSSIPAGA.NVALOIPAGA *-1) VALOR, TO_NUMBER(NULL) ID_USUARIO, SUBSTR(FUN_CONTRATO_POOL_DE_RISCO(HSSIPAGA.NNUMETITU,HSSIPAGA.DDATAIPAGA),1,1) POOL_DE_RISCO, TO_NUMBER(NULL) ID_CONTA,CCTB_CONGE,HSSIPAGA.NNUMETITU
                                  FROM HSSIPAGA, HSSPAGA, HSSTITU, HSSCONGE, HSSLOPG, HSSPLAN
                                 WHERE HSSIPAGA.NNUMEPAGA = HSSPAGA.NNUMEPAGA
                                   AND HSSIPAGA.NNUMETITU = HSSTITU.NNUMETITU
                                   AND HSSTITU.NNUMECONGE = HSSCONGE.NNUMECONGE
                                   AND HSSPAGA.NNUMELOPG  = HSSLOPG.NNUMELOPG
                                   AND HSSTITU.NNUMEPLAN  = HSSPLAN.NNUMEPLAN
                                   AND HSSPAGA.DCANCPAGA BETWEEN p_DataInicio AND p_DataFim
                                   AND HSSIPAGA.DDATAIPAGA <= DCANCPAGA
                                   AND CCTB_CONGE = 'S'
                                   AND CCTB_LOPG = 'S'
                                   AND p_cceconf IN('8','9','10')
                           )
                    )
                   GROUP BY TITULAR, DCONTTITU, DVIGETITU, DVENCPAGA, NDOCUPAGA, DGERAPAGA, DATA_INICIAL, DATA_FINAL, CCODITITU, ORDEM, CMODAPLAN, CBENETITU, CNATUTITU, CCOBEPLAN, CLEI_PLAN,
                         COMPETENCIA_BASE, SEQUENCIA, NNUMEPAGA, NVMENPAGA, NVENCPAGA, DESCRICAO, NNUMEPLAN, DCREDPAGA, DCANCPAGA,
                         PARTIDA,
                         CONTRA_PARTIDA,
                         ID_USUARIO, POOL_DE_RISCO, ID_CONTA, CCTB_CONGE,NNUMETITU
                  ORDER BY 1, 2, 3, 8
                )loop

        if reg.CCTB_CONGE = 'S' then
          v_dados.TITULAR                := reg.TITULAR;
          v_dados.CCODITITU              := reg.CCODITITU;
          v_dados.NNUMETITU              := reg.NNUMETITU;
          v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
          v_dados.SEQUENCIA              := reg.SEQUENCIA;
          v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
          v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
          v_dados.CBENETITU              := reg.CBENETITU;
          v_dados.CNATUTITU              := reg.CNATUTITU;
          v_dados.CMODAPLAN              := reg.CMODAPLAN;
          v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
          v_dados.DATA_FINAL             := reg.DATA_FINAL;
          v_dados.DESCRICAO              := reg.DESCRICAO;
          v_dados.COMPETENCIA_BASE       := reg.COMPETENCIA_BASE;
          v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
          v_dados.DCANCPAGA              := reg.DCANCPAGA;
          v_dados.DINATPAGA              := '';
          v_dados.DGERAPAGA              := reg.DGERAPAGA;
          v_dados.DVENCPAGA              := reg.DVENCPAGA;
          v_dados.DCONTTITU              := reg.DCONTTITU;
          v_dados.DCREDPAGA              := reg.DCREDPAGA;
          v_dados.DVIGETITU              := reg.DVIGETITU;
          v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
          v_dados.NNUMEUSUA              := reg.ID_USUARIO;
          v_dados.ID_USUARIO             := reg.ID_USUARIO;
          v_dados.NVENCPAGA              := reg.NVENCPAGA;
          v_dados.NVMENPAGA              := reg.NVMENPAGA;
          v_dados.POOL_DE_RISCO          := reg.POOL_DE_RISCO;
          v_dados.VALOR                  := round(reg.VALOR,2);

          if ((reg.VALOR >= 0) or (reg.SEQUENCIA = 99)) then
            v_dados.PARTIDA          := REG.PARTIDA;
            v_dados.CONTRA_PARTIDA   := REG.CONTRA_PARTIDA;
          else
            v_dados.PARTIDA          := REG.CONTRA_PARTIDA;
            v_dados.CONTRA_PARTIDA   := REG.PARTIDA;
          end if;

          pipe row (v_dados);
        end if;
      end loop;
    elsif p_Quadro = '9' and p_tipo = 'A' then
      for reg in (SELECT SUBSTR(NOME_TITULAR_BOLETO(CE.NNUMEPAGA),1,60) TITULAR, DCONTTITU, DVIGETITU, CE.DVENCPAGA, CE.NDOCUPAGA, CE.DGERAPAGA, DATA_INICIAL, DATA_FINAL, SUBSTR(RETORNA_CODIGO_CONTRATO(NNUMETITU),1,16) CCODITITU, 1 ORDEM,CE.CMODAPLAN, CE.CBENETITU,CE.CNATUTITU,CE.CCOBEPLAN,CE.CLEI_PLAN,
                         DINATPAGA ,CE.SEQUENCIA,CE.NNUMEPAGA,CE.NVMENPAGA,CE.NVENCPAGA,CE.DESCRICAO,CE.NNUMEPLAN,CE.DCREDPAGA,
                         INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                      CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                      CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,6,CE.SEQUENCIA,
                                                                      CE.ID,CE.TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,SYSDATE,FORMA_PAGAMENTO,ID_CONTA) PARTIDA,
                         INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                      CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                      CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,1,CE.SEQUENCIA,
                                                                      CE.ID,CE.TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,SYSDATE,FORMA_PAGAMENTO,ID_CONTA) CONTRA_PARTIDA,
                         SUM(VALOR) VALOR, ID_USUARIO, POOL_DE_RISCO,CONTABILIZA CCTB_CONGE,CE.NNUMETITU
                    FROM TMP_CTB_CE_COMPOSICAO_Q15 CE
                   WHERE DINATPAGA >= DATA_INICIAL
                     AND CONTABILIZA = 'S'
                     AND CE.CCINTPAGA = 'S' -- Somente os titulos que estão marcados para contabilizar a Inativação
                     AND VALOR > 0
                     AND p_cceconf IN('8','9','10')
                  GROUP BY SUBSTR(NOME_TITULAR_BOLETO(CE.NNUMEPAGA),1,60), DCONTTITU, DVIGETITU, CE.DVENCPAGA, CE.NDOCUPAGA, CE.DGERAPAGA, DATA_INICIAL, DATA_FINAL, SUBSTR(RETORNA_CODIGO_CONTRATO(NNUMETITU),1,16), 1,CE.CMODAPLAN, CE.CBENETITU,CE.CNATUTITU,CE.CCOBEPLAN,CE.CLEI_PLAN,
                           DINATPAGA,CE.SEQUENCIA,CE.NNUMEPAGA,CE.NVMENPAGA,CE.NVENCPAGA,CE.DESCRICAO,CE.NNUMEPLAN,CE.DCREDPAGA,
                           INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                        CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                        CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,6,CE.SEQUENCIA,
                                                                        CE.ID,CE.TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,SYSDATE,FORMA_PAGAMENTO,ID_CONTA),
                           INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                        CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                        CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,1,CE.SEQUENCIA,
                                                                        CE.ID,CE.TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,SYSDATE,FORMA_PAGAMENTO,ID_CONTA),
                                                                        ID_USUARIO, POOL_DE_RISCO,CONTABILIZA,CE.NNUMETITU
                   UNION ALL
                  SELECT SUBSTR(NOME_TITULAR_BOLETO(CE.NNUMEPAGA),1,60) TITULAR, DCONTTITU, DVIGETITU, CE.DVENCPAGA, CE.NDOCUPAGA, CE.DGERAPAGA, DATA_INICIAL, DATA_FINAL, SUBSTR(RETORNA_CODIGO_CONTRATO(NNUMETITU),1,16) CCODITITU, 1 ORDEM,CE.CMODAPLAN, CE.CBENETITU,CE.CNATUTITU,CE.CCOBEPLAN,CE.CLEI_PLAN,
                         DINATPAGA,CE.SEQUENCIA,CE.NNUMEPAGA,CE.NVMENPAGA,CE.NVENCPAGA,CE.DESCRICAO,CE.NNUMEPLAN,CE.DCREDPAGA,
                         INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                      CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                      CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,1,CE.SEQUENCIA,
                                                                      CE.ID,CE.TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,SYSDATE,FORMA_PAGAMENTO,ID_CONTA) PARTIDA,
                         INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                      CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                      CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,6,CE.SEQUENCIA,
                                                                      CE.ID,CE.TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,SYSDATE,FORMA_PAGAMENTO,ID_CONTA) CONTRA_PARTIDA,
                         SUM(VALOR) VALOR,ID_USUARIO, POOL_DE_RISCO,CONTABILIZA CCTB_CONGE,CE.NNUMETITU
                    FROM TMP_CTB_CE_COMPOSICAO_Q15 CE
                   WHERE DINATPAGA >= DATA_INICIAL
                     AND CONTABILIZA = 'S'
                     AND CE.CCINTPAGA = 'S'
                     AND VALOR < 0
                     AND p_cceconf IN('8','9','10')
                  GROUP BY SUBSTR(NOME_TITULAR_BOLETO(CE.NNUMEPAGA),1,60), DCONTTITU, DVIGETITU, CE.DVENCPAGA, CE.NDOCUPAGA, CE.DGERAPAGA, DATA_INICIAL, DATA_FINAL, SUBSTR(RETORNA_CODIGO_CONTRATO(NNUMETITU),1,16), 1,CE.CMODAPLAN, CE.CBENETITU,CE.CNATUTITU,CE.CCOBEPLAN,CE.CLEI_PLAN,
                           DINATPAGA,CE.SEQUENCIA,CE.NNUMEPAGA,CE.NVMENPAGA,CE.NVENCPAGA,CE.DESCRICAO,CE.NNUMEPLAN,CE.DCREDPAGA,
                           INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                        CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                        CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,1,CE.SEQUENCIA,
                                                                        CE.ID,CE.TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,SYSDATE,FORMA_PAGAMENTO,ID_CONTA),
                           INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                        CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                        CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,6,CE.SEQUENCIA,
                                                                        CE.ID,CE.TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,SYSDATE,FORMA_PAGAMENTO,ID_CONTA),
                                                                        ID_USUARIO, POOL_DE_RISCO,CONTABILIZA,CE.NNUMETITU
                   UNION ALL
                  SELECT SUBSTR(NOME_TITULAR_BOLETO(CE.NNUMEPAGA),1,60) TITULAR, DCONTTITU, DVIGETITU, CE.DVENCPAGA, CE.NDOCUPAGA, CE.DGERAPAGA, DATA_INICIAL, DATA_FINAL, SUBSTR(RETORNA_CODIGO_CONTRATO(NNUMETITU),1,16) CCODITITU, 1 ORDEM,CE.CMODAPLAN, CE.CBENETITU,CE.CNATUTITU,CE.CCOBEPLAN,CE.CLEI_PLAN,
                         DINATPAGA,CE.SEQUENCIA,CE.NNUMEPAGA,CE.NVMENPAGA,CE.NVENCPAGA,CE.DESCRICAO,CE.NNUMEPLAN,CE.DCREDPAGA,
                         INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                      CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                      CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,5,CE.SEQUENCIA,
                                                                      CE.ID,CE.TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,SYSDATE,FORMA_PAGAMENTO,ID_CONTA) PARTIDA,
                         INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                      CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                      CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,1,CE.SEQUENCIA,
                                                                      CE.ID,CE.TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,SYSDATE,FORMA_PAGAMENTO,ID_CONTA) CONTRA_PARTIDA,
                         SUM(VALOR) VALOR,ID_USUARIO, POOL_DE_RISCO,CONTABILIZA CCTB_CONGE,CE.NNUMETITU
                    FROM TMP_CTB_CE_COMPOSICAO_Q15 CE
                   WHERE DINATPAGA < DATA_INICIAL
                     AND CONTABILIZA = 'S'
                     AND DINATPAGA >= CE.DINICPAGA
                     AND TO_CHAR(DATA_FINAL,'MM/YYYY') <> TO_CHAR(p_DataInicio,'MM/YYYY')
                     AND CE.CCINTPAGA = 'S'
                     AND VALOR > 0
                     AND p_cceconf IN('8','9','10')
                   GROUP BY SUBSTR(NOME_TITULAR_BOLETO(CE.NNUMEPAGA),1,60), DCONTTITU, DVIGETITU, CE.DVENCPAGA, CE.NDOCUPAGA, CE.DGERAPAGA, DATA_INICIAL, DATA_FINAL, SUBSTR(RETORNA_CODIGO_CONTRATO(NNUMETITU),1,16), 1,CE.CMODAPLAN, CE.CBENETITU,CE.CNATUTITU,CE.CCOBEPLAN,CE.CLEI_PLAN,
                            DINATPAGA,CE.SEQUENCIA,CE.NNUMEPAGA,CE.NVMENPAGA,CE.NVENCPAGA,CE.DESCRICAO,CE.NNUMEPLAN,CE.DCREDPAGA,
                            INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                         CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                         CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,5,CE.SEQUENCIA,
                                                                         CE.ID,CE.TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,SYSDATE,FORMA_PAGAMENTO,ID_CONTA),
                            INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CE.CBENETITU,CE.CLEI_PLAN,CE.CMODAPLAN,
                                                                         CE.CNATUTITU,CE.CCOBEPLAN,CE.REDE,
                                                                         CE.TIPO_DESPESA,CE.NNUMETITU,CE.NNUMEPAGA,1,CE.SEQUENCIA,
                                                                         CE.ID,CE.TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,SYSDATE,FORMA_PAGAMENTO,ID_CONTA),
                                                                         ID_USUARIO, POOL_DE_RISCO,CONTABILIZA,CE.NNUMETITU
                   UNION ALL
                  SELECT SUBSTR(NOME_TITULAR_BOLETO(HSSPAGA.NNUMEPAGA),1,60) TITULAR, HSSTITU.DCONTTITU, HSSTITU.DVIGETITU, HSSPAGA.DVENCPAGA,
                         HSSPAGA.NDOCUPAGA, HSSPAGA.DGERAPAGA, HSSPAGA.DINICPAGA, HSSPAGA.DFINAPAGA, HSSTITU.CCODITITU, 2 ORDEM,CMODAIPAGA,CBENEIPAGA,CNATTIPAGA,CCOBEIPAGA,HSSIPAGA.CLEI_IPAGA,
                         DINATPAGA,TO_NUMBER(NULL) SEQUENCIA,HSSPAGA.NNUMEPAGA,NVMENPAGA,HSSPAGA.NVENCPAGA,HSSIPAGA.CIMPOIPAGA DESCRICAO,HSSPLAN.NNUMEPLAN,DCREDPAGA,
                         INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(HSSIPAGA.CBENEIPAGA, HSSIPAGA.CLEI_IPAGA,HSSIPAGA.CMODAIPAGA, HSSIPAGA.CNATTIPAGA,
                                                                      HSSIPAGA.CCOBEIPAGA, HSSIPAGA.CREDEIPAGA, HSSIPAGA.CTPDEIPAGA, HSSIPAGA.NNUMETITU,
                                                                      HSSPAGA.NNUMEPAGA,1, HSSIPAGA.NSEQUIPAGA, HSSIPAGA.NIDITIPAGA, HSSIPAGA.CTPESIPAGA,
                                                                      HSSIPAGA.NVALOIPAGA, HSSIPAGA.CDESPIPAGA, HSSPAGA.DPAGAPAGA, HSSPAGA.DCREDPAGA) PARTIDA,
                         INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(HSSIPAGA.CBENEIPAGA, HSSIPAGA.CLEI_IPAGA,HSSIPAGA.CMODAIPAGA, HSSIPAGA.CNATTIPAGA,
                                                                      HSSIPAGA.CCOBEIPAGA, HSSIPAGA.CREDEIPAGA, HSSIPAGA.CTPDEIPAGA, HSSIPAGA.NNUMETITU,
                                                                      HSSPAGA.NNUMEPAGA,6, HSSIPAGA.NSEQUIPAGA, HSSIPAGA.NIDITIPAGA, HSSIPAGA.CTPESIPAGA,
                                                                      HSSIPAGA.NVALOIPAGA, HSSIPAGA.CDESPIPAGA, HSSPAGA.DPAGAPAGA, HSSPAGA.DCREDPAGA) CONTRA_PARTIDA,
                         SUM(HSSIPAGA.NVALOIPAGA) *-1 VALOR, TO_NUMBER(NULL) ID_USUARIO, SUBSTR(FUN_CONTRATO_POOL_DE_RISCO(HSSIPAGA.NNUMETITU,HSSIPAGA.DDATAIPAGA),1,1) POOL_DE_RISCO,CCTB_CONGE,HSSIPAGA.NNUMETITU
                    FROM HSSIPAGA, HSSPAGA, HSSTITU, HSSCONGE, HSSLOPG, HSSPLAN
                   WHERE HSSIPAGA.NNUMEPAGA = HSSPAGA.NNUMEPAGA
                     AND HSSIPAGA.NNUMETITU = HSSTITU.NNUMETITU
                     AND HSSTITU.NNUMECONGE = HSSCONGE.NNUMECONGE
                     AND HSSPAGA.NNUMELOPG  = HSSLOPG.NNUMELOPG
                     AND HSSTITU.NNUMEPLAN  = HSSPLAN.NNUMEPLAN
                     AND HSSPAGA.DINATPAGA BETWEEN p_DataInicio AND p_DataFim
                     AND HSSIPAGA.DDATAIPAGA <= DINATPAGA AND DINATPAGA >= DINICPAGA
                     AND CCTB_CONGE = 'S'
                     AND CCTB_LOPG = 'S'
                     AND HSSPAGA.CCINTPAGA = 'S' -- Somente os titulos que estão marcados para contabilizar a Inativação
                     AND p_cceconf IN('8','9','10')
                  GROUP BY SUBSTR(NOME_TITULAR_BOLETO(HSSPAGA.NNUMEPAGA),1,60), HSSTITU.DCONTTITU, HSSTITU.DVIGETITU, HSSPAGA.DVENCPAGA,
                           HSSPAGA.NDOCUPAGA, HSSPAGA.DGERAPAGA, HSSPAGA.DINICPAGA, HSSPAGA.DFINAPAGA, HSSTITU.CCODITITU, 2,CMODAIPAGA,CBENEIPAGA,CNATTIPAGA,CCOBEIPAGA,CLEI_IPAGA,
                           DINATPAGA,HSSPAGA.NNUMEPAGA,NVMENPAGA,HSSPAGA.NVENCPAGA,HSSIPAGA.CIMPOIPAGA,HSSPLAN.NNUMEPLAN,DCREDPAGA,
                           INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(HSSIPAGA.CBENEIPAGA, HSSIPAGA.CLEI_IPAGA,HSSIPAGA.CMODAIPAGA, HSSIPAGA.CNATTIPAGA,
                                                                        HSSIPAGA.CCOBEIPAGA, HSSIPAGA.CREDEIPAGA, HSSIPAGA.CTPDEIPAGA, HSSIPAGA.NNUMETITU,
                                                                        HSSPAGA.NNUMEPAGA,1, HSSIPAGA.NSEQUIPAGA, HSSIPAGA.NIDITIPAGA, HSSIPAGA.CTPESIPAGA,
                                                                        HSSIPAGA.NVALOIPAGA, HSSIPAGA.CDESPIPAGA, HSSPAGA.DPAGAPAGA, HSSPAGA.DCREDPAGA),
                           INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(HSSIPAGA.CBENEIPAGA, HSSIPAGA.CLEI_IPAGA,HSSIPAGA.CMODAIPAGA, HSSIPAGA.CNATTIPAGA,
                                                                        HSSIPAGA.CCOBEIPAGA, HSSIPAGA.CREDEIPAGA, HSSIPAGA.CTPDEIPAGA, HSSIPAGA.NNUMETITU,
                                                                        HSSPAGA.NNUMEPAGA,6, HSSIPAGA.NSEQUIPAGA, HSSIPAGA.NIDITIPAGA, HSSIPAGA.CTPESIPAGA,
                                                                        HSSIPAGA.NVALOIPAGA, HSSIPAGA.CDESPIPAGA, HSSPAGA.DPAGAPAGA, HSSPAGA.DCREDPAGA),
                                                                        TO_NUMBER(NULL), SUBSTR(FUN_CONTRATO_POOL_DE_RISCO(HSSIPAGA.NNUMETITU,HSSIPAGA.DDATAIPAGA),1,1),CCTB_CONGE,HSSIPAGA.NNUMETITU
                  ORDER BY 1,2,3,4
                )loop

        if reg.CCTB_CONGE = 'S' then
          v_dados.TITULAR                := reg.TITULAR;
          v_dados.CCODITITU              := reg.CCODITITU;
          v_dados.NNUMETITU              := reg.NNUMETITU;
          v_dados.NNUMEPAGA              := reg.NNUMEPAGA;
          v_dados.SEQUENCIA              := reg.SEQUENCIA;
          v_dados.CLEI_PLAN              := reg.CLEI_PLAN;
          v_dados.CCOBEPLAN              := reg.CCOBEPLAN;
          v_dados.CBENETITU              := reg.CBENETITU;
          v_dados.CNATUTITU              := reg.CNATUTITU;
          v_dados.CMODAPLAN              := reg.CMODAPLAN;
          v_dados.DATA_INICIAL           := reg.DATA_INICIAL;
          v_dados.DATA_FINAL             := reg.DATA_FINAL;
          v_dados.DESCRICAO              := reg.DESCRICAO;
          v_dados.NNUMEPLAN              := reg.NNUMEPLAN;
          v_dados.DCANCPAGA              := '';
          v_dados.DGERAPAGA              := reg.DGERAPAGA;
          v_dados.DVENCPAGA              := reg.DVENCPAGA;
          v_dados.DCONTTITU              := reg.DCONTTITU;
          v_dados.DINATPAGA              := reg.DCONTTITU;
          v_dados.DCREDPAGA              := reg.DCREDPAGA;
          v_dados.DVIGETITU              := reg.DVIGETITU;
          v_dados.NDOCUPAGA              := reg.NDOCUPAGA;
          v_dados.NNUMEUSUA              := reg.ID_USUARIO;
          v_dados.ID_USUARIO             := reg.ID_USUARIO;
          v_dados.NVENCPAGA              := reg.NVENCPAGA;
          v_dados.NVMENPAGA              := reg.NVMENPAGA;
          v_dados.POOL_DE_RISCO          := reg.POOL_DE_RISCO;
          v_dados.VALOR                  := round(reg.VALOR,2);
          v_dados.PARTIDA                := REG.PARTIDA;
          v_dados.CONTRA_PARTIDA         := REG.CONTRA_PARTIDA;

          pipe row (v_dados);
        end if;
      end loop;
    end if;
  end fun_retorna_ctb_ce_composicao;

  function fun_ProcessaCsv (p_regInicio  in number  ,
                            p_regFinal   in number  ,
                            p_tamanho    in number  ,
                            p_datainicio in date    ,
                            p_datafim    in date    ,
                            p_cceconf    in varchar2,
                            p_quadro     in varchar2,
                            p_tipo       in varchar2) return clob as

    v_livro           clob;
    v_tamanho         number;
    v_Registro        varchar2(60);
    v_Repasse         varchar2(60);
    v_valor           number;
    v_valor_imp       number;
    v_codigo          hssusua.ccodiusua%type;
    v_nome            hssusua.cnomeusua%type;
    v_cpf             hssusua.c_cpfusua%type;
    v_data_inclusao   hssusua.dinclusua%type;
    v_tipo            varchar2(60);
    v_tipo_registro   varchar2(60);
    v_datencont       hsscont.datencont%type;
    v_ccatelote       hsslote.ccatelote%type;
    v_nprotlote       hsslote.nprotlote%type;
    v_habitual        varchar2(1);
    v_crazaempr       hssempr.crazaempr%type;
    v_Desc_Estab      sfpestab.cnomeestab%type;
    v_Remessao        varchar2(1);
    v_Desc_Remessao   varchar2(150);
    v_cidade_contrato hsstitu.ccidatitu%type;

    cursor cr_impressaotmp is
      select *
        from (select rownum r_id, tab.*
                from (select *
                        from table(pkg_reg_auxiliares.fun_retorna_ctb_ce_composicao(p_datainicio,p_datafim,p_cceconf,null,null,p_quadro,p_tipo))
                       order by titular,nnumetitu,partida,dconttitu,dvigetitu,dvencpaga) tab
               where rownum <= nvl(p_regfinal,v_tamanho)) tab
       where r_id >= nvl(p_reginicio,1);

    cursor cr_totalReg is
     select count(*) total
       from table(pkg_reg_auxiliares.fun_retorna_ctb_ce_composicao(p_datainicio,p_datafim,p_cceconf,null,null,p_quadro,p_tipo));

    cursor cr_dados_contrato(p_contrato in number) is
      select to_char(hsspsaud.nranspsaud) Registro,
             retorna_nome_estabelecimento(hsstitu.nnumeestab) desc_estabelecimento,
             ccidatitu
        from hsspsaud,hsstitu
       where hsspsaud.nnumepsaud = hsstitu.nnumepsaud
         and hsstitu.nnumetitu = p_contrato
      union
      select fun_retorna_cnpj_cpf_contrato(nnumetitu,0,0) Registro,
             retorna_nome_estabelecimento(nnumeestab) desc_estabelecimento,
             ccidatitu
        from hsstitu
       where hsstitu.nnumetitu = p_contrato
         and hsstitu.nnumepsaud is null;

    cursor cr_dados_repasse(p_beneficiario in number) is
      select hsspsaud.nranspsaud Repasse
        from hsspsaud, hssrepas
       where hsspsaud.nnumepsaud = hssrepas.nrepapsaud
         and hssrepas.nnumeusua  = p_beneficiario
         and hssrepas.dcancrepas is null
         and rownum = 1; -- O beneficiário poderá ser repassado em duas ou mais operadoras

    cursor cr_dados_beneficiario(p_beneficiario in number, p_vencimento in date) is
      select ccodiusua codigo, cnomeusua nome, c_cpfusua cpf, dinclusua data_inclusao,
             substr(beneficiario.tipo_categoria(ctipousua),1,40) tipo, hssplan.cfaleplan,
             valor_usuario_vencimento(nnumeusua,p_vencimento,'V') vlr_mensalidade
        from hssusua, hssplan
       where nnumeusua = p_beneficiario
         and hssusua.nnumeplan = hssplan.nnumeplan;

    cursor cr_dados_conta(p_nnumecont number) is
      select hsscont.datencont,
             hsslote.ccatelote,
             pkg_beneficiario.usuario_habitual(hsscont.nnumeusua, hsslote.dcomplote, hsscont.nlocapres) habitual,
             hsslote.nprotlote
        from hsscont,hsslote
       where hsscont.nnumecont = p_nnumecont
         and hsscont.nnumelote = hsslote.nnumelote;

    cursor cr_dados_empresa(p_nnumetitu number) is
      select hssempr.crazaempr
        from hsstitu,hssempr
       where hsstitu.nnumetitu = p_nnumetitu
         and hsstitu.nnumeempr = hssempr.nnumeempr;

  begin
    open cr_totalReg;
    fetch cr_totalReg into v_tamanho;
    close cr_totalReg;

    v_livro  := ' ';   -- clob precisa ser iniciado para uso do "append";

    for reg in cr_impressaoTmp loop
      open  cr_dados_contrato(reg.NNUMETITU);
      fetch cr_dados_contrato into v_Registro, v_Desc_Estab, v_cidade_contrato;
      close cr_dados_contrato;

      --Dados do Beneficiário
      open  cr_dados_beneficiario(reg.ID_USUARIO,reg.DVENCPAGA);
      fetch cr_dados_beneficiario into v_codigo, v_nome, v_cpf, v_data_inclusao, v_tipo, v_Remessao, v_valor;
      close cr_dados_beneficiario;

      v_Repasse := null;
      open  cr_dados_repasse(reg.ID_USUARIO);
      fetch cr_dados_repasse into v_Repasse;
      close cr_dados_repasse;

      if reg.SEQUENCIA = 1 then
        v_valor := round(v_valor,2);
      else
        v_valor := 0;
      end if;

      if p_quadro = '4' then
        if reg.ordem in ('3','4') then -- Valores de juros/desconto
          v_valor     := reg.valor;
          v_valor_imp := 0;
        elsif reg.ordem in ('5') then  -- Valores de impostos
          v_valor     := 0;
          v_valor_imp := reg.valor;
        else
          v_valor     := 0;
          v_valor_imp := 0;
        end if;

        if p_tipo = 'A' then
          dbms_lob.append(v_livro,v_CODIGO                                              || ';' ||    -- Cód.beneficiário
                                  v_NOME                                                || ';' ||    -- Nome beneficiário
                                  v_CPF                                                 || ';' ||    -- CPF beneficiário
                                  v_TIPO                                                || ';' ||    -- Categoria beneficiário
                                  v_DATA_INCLUSAO                                       || ';' );    -- Data de inclusão
        end if;

        dbms_lob.append(v_livro,reg.CCODITITU                                         || ';' ||
                                reg.TITULAR                                           || ';' ||
                                CPFCNPJ_TITULAR_BOLETO(reg.nnumepaga)                 || ';' ||
                                RETORNA_REGISTRO_PLANO(reg.nnumeplan)                 || ';' ||
                                reg.DCONTTITU                                         || ';' ||
                                reg.DVIGETITU                                         || ';' ||
                                reg.NDOCUPAGA                                         || ';' ||
                                reg.DGERAPAGA                                         || ';' ||
                                reg.DVENCPAGA                                         || ';' ||
                                reg.DATA_INICIAL                                      || ';' ||
                                reg.DATA_FINAL                                        || ';' ||
                                reg.DPAGAPAGA                                         || ';' ||
                                reg.DCREDPAGA                                         || ';' ||
                                reg.DCANCPAGA                                         || ';' ||
                                retorna_codigo_contabil(reg.Partida)                  || ';' ||
                                retorna_codigo_contabil(reg.Contra_Partida)           || ';' );

        if p_tipo = 'S' then
          dbms_lob.append(v_livro,reg.VALOR_MES_ANT                                   || ';' ||
                                  reg.VALOR_MES                                       || ';' ||
                                  reg.VALOR_MES_PROX                                  || ';' );
        end if;

        dbms_lob.append(v_livro,reg.VALOR                                             || ';' ||
                                v_valor                                               || ';' ||
                                v_valor_imp                                           || ';' ||
                                INTEGRA_CTB_PLANO.RETORNA_MODALIDADE(reg.CMODAPLAN)   || ';' ||
                                INTEGRA_CTB_PLANO.RETORNA_BENEFICIARIO(reg.CBENETITU) || ';' ||
                                INTEGRA_CTB_PLANO.RETORNA_NATUREZA(reg.CNATUTITU)     || ';' ||
                                INTEGRA_CTB_PLANO.RETORNA_COBERTURA(reg.CCOBEPLAN)    || ';' ||
                                INTEGRA_CTB_PLANO.RETORNA_LEI(reg.CLEI_PLAN)          || ';' ||
                                v_Registro                                            || ';' ||
                                retorna_nome_local_pgto(reg.NNUMELOPG)                || chr(13)); -- Local de pagamento

      elsif (p_tipo = 'A') and (p_quadro = '5')  then
        v_tipo_registro := ' ';
        v_habitual      := 'N';
        v_ccatelote     := ' ';
        v_crazaempr     := ' ';

        if reg.ID_CONTA > 0 then
          open cr_dados_conta(reg.ID_CONTA);
          fetch cr_dados_conta into v_datencont, v_ccatelote, v_habitual,v_nprotlote;
          close cr_dados_conta;
        end if;

        if (reg.ID_GUIA > 0) then
          select demisguia into v_datencont from hssguia where nnumeguia = reg.ID_GUIA;
          v_ccatelote := to_char(v_datencont,'MM/YYYY');
        end if;

        open cr_dados_empresa(reg.NNUMETITU);
        fetch cr_dados_empresa into v_crazaempr;
        close cr_dados_empresa;

        if reg.SEQUENCIA = '1' then
          v_tipo_registro := 'Copart. de Contas e Guias';
        elsif reg.SEQUENCIA = '2' then
          v_tipo_registro := 'Copart. de Guias Recebida no Caixa';
        elsif reg.SEQUENCIA = '3' then
          v_tipo_registro := 'Carteirinhas';
        elsif (reg.SEQUENCIA = '4') or (reg.SEQUENCIA = '5') then
          v_tipo_registro := 'Acréscimos e Descontos do Tipo Despesa Assistencial';
        elsif reg.SEQUENCIA = '6' then
          v_tipo_registro := 'Taxa administração';
        elsif reg.SEQUENCIA = '7' then
          v_tipo_registro := 'Diferença de tabela';
        end if;

        dbms_lob.append(v_livro,reg.PARTIDA                                      || ';' ||    -- Código contábil
                        fun_nota_fiscal_mensalidade(reg.NNUMEPAGA,'N','N','N')   || ';' ||    -- Nota Fiscal
                        reg.ID_GUIA                                              || ';' ||    -- Guia
                        reg.ID_CONTA                                             || ';' ||    -- Conta
                        v_nprotlote                                              || ';' ||    -- Lote
                        reg.DGERAPAGA                                            || ';' ||    -- Data de geração da fatura
                        reg.DPAGAPAGA                                            || ';' ||    -- Data de pagamento
                        v_datencont                                              || ';' ||    -- Data de atendimento conta / Emissão da guia
                        reg.CCODITITU                                            || ';' ||    -- Contrato
                        v_nome                                                   || ';' ||    -- Usuario
                        v_crazaempr                                              || ';' ||    -- Empresa
                        INTEGRA_CTB_PLANO.RETORNA_MODALIDADE(reg.CMODAPLAN)      || ';' ||    -- Modalidade
                        INTEGRA_CTB_PLANO.RETORNA_LEI(reg.CLEI_PLAN)             || ';' ||    -- Lei
                        INTEGRA_CTB_PLANO.RETORNA_NATUREZA(reg.CNATUTITU)        || ';' ||    -- Natureza
                        INTEGRA_CTB_PLANO.RETORNA_COBERTURA(reg.CCOBEPLAN)       || ';' ||    -- Cobertura
                        INTEGRA_CTB_PLANO.RETORNA_BENEFICIARIO(reg.CBENETITU)    || ';' ||    -- Tipo de Beneficiário
                        INTEGRA_CTB_PLANO.RETORNA_TIPO_DESPESA(reg.TIPO_DESPESA) || ';' ||    -- Tipo de despesa
                        INTEGRA_CTB_PLANO.RETORNA_REDE(reg.REDE)                 || ';' ||    -- Rede
                        reg.VALOR                                                || ';' ||    -- Valor cobrado dos usuários
                        reg.PAGO_PRESTADOR                                       || ';' ||    -- Valor pago ao prestador
                        v_ccatelote                                              || ';' ||    -- Competência de atendimento do lote / Emissão da guia
                        v_tipo_registro                                          || ';' ||    -- Tipo de registro
                        v_habitual                                               || ';' ||    -- Beneficiário Habitual? (S/N)
                        reg.POOL_DE_RISCO                                        || ';' ||    -- POOL DE RISCO
                        retorna_documento_mensalidade(reg.NNUMEPAGA)             || ';' ||    -- Documento
                        nvl(v_Repasse,v_Registro)                                || ';' ||    -- Identificação do contratante(CNPJ,CPF ou Reg. ANS operadora contrato assumido)
                        v_Desc_Estab                                             ||chr(13));  -- Estabelecimento

      elsif ((p_tipo = 'A') and ((p_quadro = '6') or (p_quadro = '7') or (p_quadro = '8') or (p_quadro = '9') or (p_quadro = '10'))) then

        dbms_lob.append(v_livro,v_CODIGO                                              || ';' ||    -- Cód.beneficiário
                                v_NOME                                                || ';' ||    -- Nome beneficiário
                                v_CPF                                                 || ';' ||    -- CPF beneficiário
                                v_TIPO                                                || ';' ||    -- Categoria
                                v_DATA_INCLUSAO                                       || ';' ||    -- Data de inclusão
                                reg.CCODITITU                                         || ';' ||    -- Contrato
                                v_cidade_contrato                                     || ';' ||    -- Cidade do contrato
                                reg.TITULAR                                           || ';' ||    -- Titular/Empresa
                                CPFCNPJ_TITULAR_BOLETO(reg.NNUMEPAGA)                 || ';' ||    -- CNPJ / CPF
                                RETORNA_REGISTRO_PLANO(reg.NNUMEPLAN)                 || ';' ||    -- Numero do registro do plano
                                reg.DCONTTITU                                         || ';' ||    -- Data contrato
                                reg.DVIGETITU                                         || ';' ||    -- Vigência contrato
                                reg.NDOCUPAGA                                         || ';' ||    -- Documento
                                reg.DGERAPAGA                                         || ';' ||    -- Data de Emissão
                                reg.DVENCPAGA                                         || ';' ||    -- Data do vencimento da contraprestação
                                reg.DCREDPAGA                                         || ';' ||    -- Data do recebimento
                                reg.NVMENPAGA                                         || ';' ||    -- Valor Contrato
                                reg.DATA_INICIAL                                      || ';' ||    -- Periodo de vigencia contratual (Inicio)
                                reg.DATA_FINAL                                        || ';' );    -- Periodo de vigencia contratual (Fim)

        if (p_Quadro = '6' or p_Quadro = '10') then
          dbms_lob.append(v_livro,TO_CHAR(reg.COMPETENCIA_BASE_RN314,'MM/YYYY')         || ';' );    -- Mês
        elsif (p_quadro = '7') or (p_quadro = '8') then
          dbms_lob.append(v_livro,TO_CHAR(reg.COMPETENCIA_BASE,'MM/YYYY')               || ';' );    -- Mês
        elsif (p_quadro = '9') then
          dbms_lob.append(v_livro,TO_CHAR(reg.DINATPAGA,'MM/YYYY')                      || ';' );    -- Mês
        end if;

        v_Desc_Remessao := '';
        if (v_Remessao = 'N') then
          v_Desc_Remessao := 'Não';
        elsif (v_Remessao = 'S') then
          v_Desc_Remessao := 'Remissão de um ano de mensalidades';
        elsif (v_Remessao = 'A') then
          v_Desc_Remessao := 'Remissão até completar o ano contratual';
        elsif (v_Remessao = 'C') then
          v_Desc_Remessao := 'Remissão de cinco anos de mensalidades';
        elsif (v_Remessao = 'T') then
          v_Desc_Remessao := 'Remissão de três anos de mensalidades';
        elsif (v_Remessao = 'B') then
          v_Desc_Remessao := 'Remissão de três anos de mensalidades exceto para agregados';
        elsif (v_Remessao = 'M') then
          v_Desc_Remessao := 'Remissão manual';
        elsif (v_Remessao = 'G') then
          v_Desc_Remessao := 'Remissão de cinco anos de todos os gastos';
        end if;

        dbms_lob.append(v_livro,retorna_codigo_contabil(reg.PARTIDA)                  || ';' ||    -- Partida
                                retorna_codigo_contabil(reg.CONTRA_PARTIDA)           || ';' ||    -- Contra-partida
                                v_valor                                               || ';' ||    -- Valor mensalidade
                                reg.VALOR                                             || ';' ||    -- Valor (R$)
                                reg.NVENCPAGA                                         || ';' ||    -- Valor da contraprestação
                                reg.DESCRICAO                                         || ';' ||    -- Tipo receita
                                INTEGRA_CTB_PLANO.RETORNA_MODALIDADE(reg.CMODAPLAN)   || ';' ||    -- Modalidade
                                INTEGRA_CTB_PLANO.RETORNA_BENEFICIARIO(reg.CBENETITU) || ';' ||    -- Beneficiário
                                INTEGRA_CTB_PLANO.RETORNA_NATUREZA(reg.CNATUTITU)     || ';' ||    -- Natureza
                                INTEGRA_CTB_PLANO.RETORNA_COBERTURA(reg.CCOBEPLAN)    || ';' ||    -- Cobertura
                                INTEGRA_CTB_PLANO.RETORNA_LEI(reg.CLEI_PLAN)          || ';' ||    -- Lei
                                reg.POOL_DE_RISCO                                     || ';' ||    -- POOL DE RISCO
                                reg.DCANCPAGA                                         || ';' ||    -- Data de cancelamento
                                reg.DINATPAGA                                         || ';' ||    -- Data de inativação
                                nvl(v_Repasse,v_Registro)                             || ';' ||    -- Identificação do contratante(CNPJ,CPF ou Reg. ANS operadora contrato assumido)
                                v_Desc_Estab                                          || ';' ||    -- Estabelecimento
                                v_Desc_Remessao                                       || chr(13)); -- Remissão por falecimento
      end if;
    end loop;
    return trim(v_livro);
  end fun_ProcessaCsv;
--Fim do processamento de mensalidades

--Início do processamento de contas médicas
  function eventos_conhecidos (p_DataInicio in Date default null, p_DataFim in Date default null, p_IdConta in number default null, p_Quadro in varchar2 default null) return typ_tb_eventos_conhecidos pipelined as
    v_dados    typ_eventos_conhecidos;
    v_habitual varchar2(1);

  begin

    --Registros que estão na fincpre, caso não tenha não efetuar o SQL.
    for conta in (select hsscont.nnumecont,hsscont.nnumeusua,hsscont.datencont,hsscont.nlocapres, hsslote.dcomplote, to_number(null) id_fincpre_origem
                    from hsscont, hsslote, fincpre
                   where p_Quadro is null
                     and p_IdConta is not null
                     and hsscont.nnumecont = p_IdConta
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.cgpaglote <> 'R'
                     and hsscont.nnumecont = fincpre.nnumecont
                  group by hsscont.nnumecont,hsscont.nnumeusua,hsscont.datencont,hsscont.nlocapres, hsslote.dcomplote
                  union all
                  select hsscont.nnumecont,hsscont.nnumeusua,hsscont.datencont,hsscont.nlocapres, hsslote.dcomplote,to_number(null) id_fincpre_origem
                    from hsscont, hsslote
                   where p_Quadro = '0'
                     and ((hsscont.nnumecont = p_IdConta) or (p_IdConta is null))
                     and exists (select nnumecont
                                   from fincpre
                                  where fincpre.nnumecont = hsscont.nnumecont)
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.dcomplote >= p_DataInicio
                     and hsslote.dcomplote < p_DataFim +1
                     and hsslote.cgpaglote <> 'R'
                   union all
                  select hsscont.nnumecont,hsscont.nnumeusua,hsscont.datencont,hsscont.nlocapres,
                         decode(nvl(cdctbeven,ccevpconf),'E',finppre.demisppre,'U',Last_Day(finppre.demisppre),finppre.dpagappre) dcomplote, origem.nnumecpre id_fincpre_origem
                    from hsscont, fincpre origem, finadpre, fincpre destino, finppre , fineven, finconf
                   where p_Quadro = '0'
                     and ((hsscont.nnumecont = p_IdConta) or (p_IdConta is null))
                     and hsscont.nnumecont = origem.nnumecont
                     and origem.nnumecpre = finadpre.norigcpre
                     and finadpre.nnumeadpre = destino.nnumeadpre
                     and destino.nnumeppre = finppre.nnumeppre
                     and decode(nvl(cdctbeven,ccevpconf),'E',finppre.demisppre,'U',Last_Day(finppre.demisppre),finppre.dpagappre) >= p_DataInicio
                     and decode(nvl(cdctbeven,ccevpconf),'E',finppre.demisppre,'U',Last_Day(finppre.demisppre),finppre.dpagappre) < p_DataFim +1
                     and destino.nnumeeven = fineven.nnumeeven
                     and fineven.cdc__even = 'C'
                   group by hsscont.nnumecont,hsscont.nnumeusua,hsscont.datencont,hsscont.nlocapres,
                            decode(nvl(cdctbeven,ccevpconf),'E',finppre.demisppre,'U',Last_Day(finppre.demisppre),finppre.dpagappre), origem.nnumecpre) loop

      v_habitual := beneficiario.fun_usuario_habitual(conta.nnumeusua,conta.dcomplote,conta.nlocapres);

      -- Pagamento de honorario medico.
      -- Observar o join com hsspmed
      -- ctipopmed da view vem diretamente da ctipopmed da hsspmed
      for reg in (select hsscont.nnumeusua,hsscont.nnumetitu nnumetitu_cont,hsscont.nnumeclcon,
                         hsscont.dcriacont,hsscont.ccortcont,hsscont.datencont,hsscont.daltacont,
                         hsscont.cambucont,hsscont.csip_cont,hsscont.cdespcont,hsscont.ctipocont,
                         fincpre.nnumecont,fincpre.ccodipmed,fincpre.nnumeppre,fincpre.nnumetaxa,
                         fincpre.nnumeglosa,fincpre.nnumecpre,fincpre.catoicpre,fincpre.nnumetcon,
                         fincpre.nnumemcon,fincpre.nnumemmcon,fincpre.cato_cpre ato,fincpre.cnatucpre,
                         0 hospitalar, round(fincpre.nvalocpre,2) honorarios,
                         hsspmed.cnomepmed,hsspmed.ctipopmed,
                         hsslote.nnumeconge,hsslote.nnumelote,hsslote.nprotlote,hsslote.nnumeestab,
                         hsslote.cglosalote,hsslote.dprevlote,hsslote.drecelote,hsslote.cprovlote,
                         hsslote.ctpaglote,hsslote.ccomplote,hsslote.dcomplote,hsslote.cdesclote,
                         hsslote.cnotalote,hsslote.cgpaglote,
                         to_number(nvl(to_char(hsslote.drecelote,'DD'),'01')) dia,
                         nvl(cctb_conge,'S') cctb_conge,
                         finppre.nnumepres,finppre.nnumecppre,finppre.dpagappre,finppre.demisppre,
                         finpres.ccgc_pres,finpres.nnumeclapr,finpres.ccodipres,finpres.cpesspres,
                         finpres.cnomepres,finpres.cfconpres,finpres.catenpres, finpres.cgruppres,
                         finpres.ccredpres,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres,
                         solicitante.cgruppres grupo_solicitante,solicitante.credepres rede_solicitante, solicitante.ccredpres credenciamento_solicitante,
                         nnumepcon, fincpre.nfacacpre,1 tipo,hsscont.nlocapres, hsslote.ccatelote,fincpre.nnumepacot,fincpre.ctpmncpre,
                         fincpre.nnumea550r
                    from hsscont,fincpre,hsspmed,hsslote,hssconge,finppre,finpres,finpres solicitante
                   where hsscont.nnumecont = conta.nnumecont
                     and conta.id_fincpre_origem is null
                     and hsscont.nnumecont = fincpre.nnumecont
                     and fincpre.ccodipmed = hsspmed.ccodipmed
                     and fincpre.nnumelote = hsslote.nnumelote
                     and hsslote.cgpaglote <> 'R'
                     and hsslote.nnumeconge = hssconge.nnumeconge(+)
                     and fincpre.nnumeppre = finppre.nnumeppre
                     and finppre.nnumepres = finpres.nnumepres
                     and hsscont.nsolipres = solicitante.nnumepres(+)
                   union all
                  select hsscont.nnumeusua,hsscont.nnumetitu nnumetitu_cont,hsscont.nnumeclcon,
                         hsscont.dcriacont,hsscont.ccortcont,hsscont.datencont,hsscont.daltacont,
                         hsscont.cambucont,hsscont.csip_cont,hsscont.cdespcont,hsscont.ctipocont,
                         origem.nnumecont,origem.ccodipmed,destino.nnumeppre,origem.nnumetaxa,
                         origem.nnumeglosa,origem.nnumecpre,origem.catoicpre,origem.nnumetcon,
                         origem.nnumemcon,origem.nnumemmcon,origem.cato_cpre ato,origem.cnatucpre,
                         0 hospitalar, round(destino.nvalocpre,2) honorarios,
                         hsspmed.cnomepmed,hsspmed.ctipopmed,
                         hsslote.nnumeconge,hsslote.nnumelote,hsslote.nprotlote,hsslote.nnumeestab,
                         hsslote.cglosalote,finppre.dpagappre dprevlote,finppre.demisppre drecelote,hsslote.cprovlote,
                         hsslote.ctpaglote,to_char(decode(nvl(cdctbeven,ccevpconf),'E',finppre.demisppre,'U',Last_Day(finppre.demisppre),finppre.dpagappre),'mm/yyyy') ccomplote,
                         decode(nvl(cdctbeven,ccevpconf),'E',finppre.demisppre,'U',Last_Day(finppre.demisppre),finppre.dpagappre) dcomplote,hsslote.cdesclote,
                         hsslote.cnotalote,hsslote.cgpaglote,
                         to_number(nvl(to_char(finppre.demisppre,'DD'),'01')) dia,
                         nvl(cctb_conge,'S') cctb_conge,
                         finppre.nnumepres,finppre.nnumecppre,finppre.dpagappre,finppre.demisppre,
                         finpres.ccgc_pres,finpres.nnumeclapr,finpres.ccodipres,finpres.cpesspres,
                         finpres.cnomepres,finpres.cfconpres,finpres.catenpres, finpres.cgruppres,
                         finpres.ccredpres,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres,
                         solicitante.cgruppres grupo_solicitante,solicitante.credepres rede_solicitante, solicitante.ccredpres credenciamento_solicitante,
                         origem.nnumepcon, origem.nfacacpre,1 tipo,hsscont.nlocapres, hsslote.ccatelote,origem.nnumepacot,origem.ctpmncpre,
                         origem.nnumea550r
                    from hsscont,fincpre origem,fincpre destino,finadpre,hsspmed,hsslote,hssconge,finppre,finpres,finpres solicitante,fineven,finconf
                   where hsscont.nnumecont = conta.nnumecont
                     and origem.nnumecpre = conta.id_fincpre_origem
                     and hsscont.nnumecont = origem.nnumecont
                     and origem.nnumecpre = finadpre.norigcpre
                     and finadpre.nnumeadpre = destino.nnumeadpre
                     and origem.ccodipmed = hsspmed.ccodipmed
                     and origem.nnumelote = hsslote.nnumelote
                     and hsslote.cgpaglote <> 'R'
                     and hsslote.nnumeconge = hssconge.nnumeconge(+)
                     and destino.nnumeppre = finppre.nnumeppre
                     and finppre.nnumepres = finpres.nnumepres
                     and hsscont.nsolipres = solicitante.nnumepres(+)
                     and destino.nnumeeven = fineven.nnumeeven) loop

        v_dados.NNUMECONT                  := reg.NNUMECONT;
        v_dados.NNUMECONGE                 := reg.NNUMECONGE;
        v_dados.NNUMEUSUA                  := reg.NNUMEUSUA;
        v_dados.NNUMETITU_CONT             := reg.NNUMETITU_CONT;
        v_dados.CREDEPRES                  := reg.CREDEPRES;
        v_dados.CCGC_PRES                  := reg.CCGC_PRES;
        v_dados.DCRIACONT                  := reg.DCRIACONT;
        v_dados.CCORTCONT                  := reg.CCORTCONT;
        v_dados.DATENCONT                  := reg.DATENCONT;
        v_dados.DALTACONT                  := reg.DALTACONT;
        v_dados.DPREVLOTE                  := reg.DPREVLOTE;
        v_dados.DRECELOTE                  := reg.DRECELOTE;
        v_dados.CPROVLOTE                  := reg.CPROVLOTE;
        v_dados.HOSPITALAR                 := reg.HOSPITALAR;
        v_dados.HONORARIOS                 := reg.HONORARIOS;
        v_dados.NNUMEPRES                  := reg.NNUMEPRES;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CCOMPLOTE                  := reg.CCOMPLOTE;
        v_dados.CTIPOPMED                  := reg.CTIPOPMED;
        v_dados.DCOMPLOTE                  := reg.DCOMPLOTE;
        v_dados.CDESCLOTE                  := reg.CDESCLOTE;
        v_dados.DIA                        := reg.DIA;
        v_dados.CPESSPRES                  := reg.CPESSPRES;
        v_dados.CNOMEPRES                  := reg.CNOMEPRES;
        v_dados.NNUMELOTE                  := reg.NNUMELOTE;
        v_dados.NPROTLOTE                  := reg.NPROTLOTE;
        v_dados.CFCONPRES                  := reg.CFCONPRES;
        v_dados.CCODIPMED                  := reg.CCODIPMED;
        v_dados.CNOMEPMED                  := reg.CNOMEPMED;
        v_dados.ATO                        := reg.ATO;
        v_dados.DPAGAPPRE                  := reg.DPAGAPPRE;
        v_dados.DEMISPPRE                  := reg.DEMISPPRE;
        v_dados.NNUMEPPRE                  := reg.NNUMEPPRE;
        v_dados.CAMBUCONT                  := reg.CAMBUCONT;
        v_dados.CSIP_CONT                  := reg.CSIP_CONT;
        v_dados.CNOTALOTE                  := reg.CNOTALOTE;
        v_dados.CDESPCONT                  := reg.CDESPCONT;
        v_dados.NNUMEPCON                  := reg.NNUMEPCON;
        v_dados.NNUMETAXA                  := reg.NNUMETAXA;
        v_dados.TIPO                       := reg.TIPO;
        v_dados.CGPAGLOTE                  := reg.CGPAGLOTE;
        v_dados.NNUMEESTAB                 := reg.NNUMEESTAB;
        v_dados.CATENPRES                  := reg.CATENPRES;
        v_dados.CGRUPPRES                  := reg.CGRUPPRES;
        v_dados.CTIPOCONT                  := reg.CTIPOCONT;
        v_dados.NNUMEGLOSA                 := reg.NNUMEGLOSA;
        v_dados.CGLOSALOTE                 := reg.CGLOSALOTE;
        v_dados.NNUMECLCON                 := reg.NNUMECLCON;
        v_dados.CCREDPRES                  := reg.CCREDPRES;
        v_dados.CNATUCPRE                  := reg.CNATUCPRE;
        v_dados.GRUPO_SOLICITANTE          := reg.GRUPO_SOLICITANTE;
        v_dados.REDE_SOLICITANTE           := reg.REDE_SOLICITANTE;
        v_dados.CREDENCIAMENTO_SOLICITANTE := reg.CREDENCIAMENTO_SOLICITANTE;
        v_dados.NNUMECPPRE                 := reg.NNUMECPPRE;
        v_dados.NNUMECPRE                  := reg.NNUMECPRE;
        v_dados.CATOICPRE                  := reg.CATOICPRE;
        v_dados.CCTB_CONGE                 := reg.CCTB_CONGE;
        v_dados.CCODIPRES                  := reg.CCODIPRES;
        v_dados.NNUMECLAPR                 := reg.NNUMECLAPR;
        v_dados.NNUMETCON                  := reg.NNUMETCON;
        v_dados.NNUMEMCON                  := reg.NNUMEMCON;
        v_dados.NNUMEMMCON                 := reg.NNUMEMMCON;
        v_dados.NFACACPRE                  := reg.NFACACPRE;
        v_dados.NLOCAPRES                  := reg.NLOCAPRES;
        v_dados.CCATELOTE                  := reg.CCATELOTE;
        v_dados.NNUMEPACOT                 := reg.NNUMEPACOT;
        v_dados.CTPMNCPRE                  := reg.CTPMNCPRE;
        v_dados.NORIGCPRE                  := conta.id_fincpre_origem;
        v_dados.NNUMEA550R                 := reg.NNUMEA550R;
        pipe row (v_dados);
      end loop;

      -- Pagamento de taxas
      -- ctipopmed da view fica com '='
      for reg in (select hsscont.nnumeusua,hsscont.nnumetitu nnumetitu_cont,hsscont.nnumeclcon,
                         hsscont.dcriacont,hsscont.ccortcont,hsscont.datencont,hsscont.daltacont,
                         hsscont.cambucont,hsscont.csip_cont,hsscont.cdespcont,hsscont.ctipocont,
                         fincpre.nnumecont,to_char(null) ccodipmed,fincpre.nnumeppre,fincpre.nnumetaxa,
                         fincpre.nnumeglosa,fincpre.nnumecpre,fincpre.catoicpre,fincpre.nnumetcon,
                         fincpre.nnumemcon,fincpre.nnumemmcon,fincpre.cato_cpre ato,fincpre.cnatucpre,
                         round(fincpre.nvalocpre,2) hospitalar,0 honorarios,
                         to_char(null) cnomepmed,'=' ctipopmed,
                         hsslote.nnumeconge,hsslote.nnumelote,hsslote.nprotlote,hsslote.nnumeestab,
                         hsslote.cglosalote,hsslote.dprevlote,hsslote.drecelote,hsslote.cprovlote,
                         hsslote.ctpaglote,hsslote.ccomplote,hsslote.dcomplote,hsslote.cdesclote,
                         hsslote.cnotalote,hsslote.cgpaglote,
                         to_number(nvl(to_char(hsslote.drecelote,'DD'),'01')) dia,
                         nvl(cctb_conge,'S') cctb_conge,
                         finppre.nnumepres,finppre.nnumecppre,finppre.dpagappre,finppre.demisppre,
                         finpres.ccgc_pres,finpres.nnumeclapr,finpres.ccodipres,finpres.cpesspres,
                         finpres.cnomepres,finpres.cfconpres,finpres.catenpres, finpres.cgruppres,
                         finpres.ccredpres,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres,
                         solicitante.cgruppres grupo_solicitante,solicitante.credepres rede_solicitante, solicitante.ccredpres credenciamento_solicitante,
                         nnumepcon, fincpre.nfacacpre, 2 tipo,hsscont.nlocapres, hsslote.ccatelote,fincpre.nnumepacot,fincpre.ctpmncpre,
                         fincpre.nnumea550r
                    from hsscont,fincpre,hsslote,hssconge,finppre,finpres,finpres solicitante
                   where hsscont.nnumecont = conta.nnumecont
                     and conta.id_fincpre_origem is null
                     and hsslote.nnumelote = fincpre.nnumelote
                     and fincpre.ccodipmed is null
                     and fincpre.cnatucpre = 'T'
                     and fincpre.nnumeadpre is null
                     and hsslote.cgpaglote <> 'R'
                     and hsslote.nnumeconge = hssconge.nnumeconge(+)
                     and fincpre.nnumecont = hsscont.nnumecont
                     and fincpre.nnumeppre = finppre.nnumeppre
                     and finppre.nnumepres = finpres.nnumepres
                     and hsscont.nsolipres = solicitante.nnumepres(+)
                   union all
                   select hsscont.nnumeusua,hsscont.nnumetitu nnumetitu_cont,hsscont.nnumeclcon,
                         hsscont.dcriacont,hsscont.ccortcont,hsscont.datencont,hsscont.daltacont,
                         hsscont.cambucont,hsscont.csip_cont,hsscont.cdespcont,hsscont.ctipocont,
                         origem.nnumecont,to_char(null) ccodipmed,destino.nnumeppre,origem.nnumetaxa,
                         origem.nnumeglosa,origem.nnumecpre,origem.catoicpre,origem.nnumetcon,
                         origem.nnumemcon,origem.nnumemmcon,origem.cato_cpre ato,origem.cnatucpre,
                         round(destino.nvalocpre,2) hospitalar,0 honorarios,
                         to_char(null) cnomepmed,'=' ctipopmed,
                         hsslote.nnumeconge,hsslote.nnumelote,hsslote.nprotlote,hsslote.nnumeestab,
                         hsslote.cglosalote,finppre.dpagappre dprevlote, finppre.demisppre drecelote,hsslote.cprovlote,
                         hsslote.ctpaglote,to_char(decode(nvl(cdctbeven,ccevpconf),'E',finppre.demisppre,'U',Last_Day(finppre.demisppre),finppre.dpagappre),'mm/yyyy') ccomplote,
                         decode(nvl(cdctbeven,ccevpconf),'E',finppre.demisppre,'U',Last_Day(finppre.demisppre),finppre.dpagappre) dcomplote,hsslote.cdesclote,
                         hsslote.cnotalote,hsslote.cgpaglote,
                         to_number(nvl(to_char(finppre.demisppre,'DD'),'01')) dia,
                         nvl(cctb_conge,'S') cctb_conge,
                         finppre.nnumepres,finppre.nnumecppre,finppre.dpagappre,finppre.demisppre,
                         finpres.ccgc_pres,finpres.nnumeclapr,finpres.ccodipres,finpres.cpesspres,
                         finpres.cnomepres,finpres.cfconpres,finpres.catenpres, finpres.cgruppres,
                         finpres.ccredpres,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres,
                         solicitante.cgruppres grupo_solicitante,solicitante.credepres rede_solicitante, solicitante.ccredpres credenciamento_solicitante,
                         origem.nnumepcon, origem.nfacacpre, 2 tipo,hsscont.nlocapres, hsslote.ccatelote,origem.nnumepacot,origem.ctpmncpre,
                         origem.nnumea550r
                    from hsscont,fincpre origem, fincpre destino, finadpre, hsslote,hssconge,finppre,finpres,finpres solicitante, fineven, finconf
                   where hsscont.nnumecont = conta.nnumecont
                     and origem.nnumecpre = conta.id_fincpre_origem
                     and hsslote.nnumelote = origem.nnumelote
                     and hsslote.cgpaglote <> 'R'
                     and hsslote.nnumeconge = hssconge.nnumeconge(+)
                     and origem.nnumecont = hsscont.nnumecont
                     and origem.nnumecpre = finadpre.norigcpre
                     and origem.ccodipmed is null
                     and origem.cnatucpre = 'T'
                     and origem.nnumeadpre is null
                     and finadpre.nnumeadpre = destino.nnumeadpre
                     and destino.nnumeppre = finppre.nnumeppre
                     and finppre.nnumepres = finpres.nnumepres
                     and hsscont.nsolipres = solicitante.nnumepres(+)
                     and destino.nnumeeven = fineven.nnumeeven) loop

        v_dados.NNUMECONT                  := reg.NNUMECONT;
        v_dados.NNUMECONGE                 := reg.NNUMECONGE;
        v_dados.NNUMEUSUA                  := reg.NNUMEUSUA;
        v_dados.NNUMETITU_CONT             := reg.NNUMETITU_CONT;
        v_dados.CREDEPRES                  := reg.CREDEPRES;
        v_dados.CCGC_PRES                  := reg.CCGC_PRES;
        v_dados.DCRIACONT                  := reg.DCRIACONT;
        v_dados.CCORTCONT                  := reg.CCORTCONT;
        v_dados.DATENCONT                  := reg.DATENCONT;
        v_dados.DALTACONT                  := reg.DALTACONT;
        v_dados.DPREVLOTE                  := reg.DPREVLOTE;
        v_dados.DRECELOTE                  := reg.DRECELOTE;
        v_dados.CPROVLOTE                  := reg.CPROVLOTE;
        v_dados.HOSPITALAR                 := reg.HOSPITALAR;
        v_dados.HONORARIOS                 := reg.HONORARIOS;
        v_dados.NNUMEPRES                  := reg.NNUMEPRES;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CCOMPLOTE                  := reg.CCOMPLOTE;
        v_dados.CTIPOPMED                  := reg.CTIPOPMED;
        v_dados.DCOMPLOTE                  := reg.DCOMPLOTE;
        v_dados.CDESCLOTE                  := reg.CDESCLOTE;
        v_dados.DIA                        := reg.DIA;
        v_dados.CPESSPRES                  := reg.CPESSPRES;
        v_dados.CNOMEPRES                  := reg.CNOMEPRES;
        v_dados.NNUMELOTE                  := reg.NNUMELOTE;
        v_dados.NPROTLOTE                  := reg.NPROTLOTE;
        v_dados.CFCONPRES                  := reg.CFCONPRES;
        v_dados.CCODIPMED                  := reg.CCODIPMED;
        v_dados.CNOMEPMED                  := reg.CNOMEPMED;
        v_dados.ATO                        := reg.ATO;
        v_dados.DPAGAPPRE                  := reg.DPAGAPPRE;
        v_dados.DEMISPPRE                  := reg.DEMISPPRE;
        v_dados.NNUMEPPRE                  := reg.NNUMEPPRE;
        v_dados.CAMBUCONT                  := reg.CAMBUCONT;
        v_dados.CSIP_CONT                  := reg.CSIP_CONT;
        v_dados.CNOTALOTE                  := reg.CNOTALOTE;
        v_dados.CDESPCONT                  := reg.CDESPCONT;
        v_dados.NNUMEPCON                  := reg.NNUMEPCON;
        v_dados.NNUMETAXA                  := reg.NNUMETAXA;
        v_dados.TIPO                       := reg.TIPO;
        v_dados.CGPAGLOTE                  := reg.CGPAGLOTE;
        v_dados.NNUMEESTAB                 := reg.NNUMEESTAB;
        v_dados.CATENPRES                  := reg.CATENPRES;
        v_dados.CGRUPPRES                  := reg.CGRUPPRES;
        v_dados.CTIPOCONT                  := reg.CTIPOCONT;
        v_dados.NNUMEGLOSA                 := reg.NNUMEGLOSA;
        v_dados.CGLOSALOTE                 := reg.CGLOSALOTE;
        v_dados.NNUMECLCON                 := reg.NNUMECLCON;
        v_dados.CCREDPRES                  := reg.CCREDPRES;
        v_dados.CNATUCPRE                  := reg.CNATUCPRE;
        v_dados.GRUPO_SOLICITANTE          := reg.GRUPO_SOLICITANTE;
        v_dados.REDE_SOLICITANTE           := reg.REDE_SOLICITANTE;
        v_dados.CREDENCIAMENTO_SOLICITANTE := reg.CREDENCIAMENTO_SOLICITANTE;
        v_dados.NNUMECPPRE                 := reg.NNUMECPPRE;
        v_dados.NNUMECPRE                  := reg.NNUMECPRE;
        v_dados.CATOICPRE                  := reg.CATOICPRE;
        v_dados.CCTB_CONGE                 := reg.CCTB_CONGE;
        v_dados.CCODIPRES                  := reg.CCODIPRES;
        v_dados.NNUMECLAPR                 := reg.NNUMECLAPR;
        v_dados.NNUMETCON                  := reg.NNUMETCON;
        v_dados.NNUMEMCON                  := reg.NNUMEMCON;
        v_dados.NNUMEMMCON                 := reg.NNUMEMMCON;
        v_dados.NFACACPRE                  := reg.NFACACPRE;
        v_dados.NLOCAPRES                  := reg.NLOCAPRES;
        v_dados.CCATELOTE                  := reg.CCATELOTE;
        v_dados.NNUMEPACOT                 := reg.NNUMEPACOT;
        v_dados.CTPMNCPRE                  := reg.CTPMNCPRE;
        v_dados.NORIGCPRE                  := conta.id_fincpre_origem;
        v_dados.NNUMEA550R                 := reg.NNUMEA550R;
        pipe row (v_dados);
      end loop;

      -- Pagamento de materiais
      -- ctipopmed da view fica com '<'
      for reg in (select hsscont.nnumeusua,hsscont.nnumetitu nnumetitu_cont,hsscont.nnumeclcon,
                         hsscont.dcriacont,hsscont.ccortcont,hsscont.datencont,hsscont.daltacont,
                         hsscont.cambucont,hsscont.csip_cont,hsscont.cdespcont,hsscont.ctipocont,
                         fincpre.nnumecont,to_char(null)ccodipmed,fincpre.nnumeppre,fincpre.nnumetaxa,
                         fincpre.nnumeglosa,fincpre.nnumecpre,fincpre.catoicpre,fincpre.nnumetcon,
                         fincpre.nnumemcon,fincpre.nnumemmcon,fincpre.cato_cpre ato,fincpre.cnatucpre,
                         round(fincpre.nvalocpre,2) hospitalar,0 honorarios,
                         to_char(null) cnomepmed,'<' ctipopmed,
                         hsslote.nnumeconge,hsslote.nnumelote,hsslote.nprotlote,hsslote.nnumeestab,
                         hsslote.cglosalote,hsslote.dprevlote,hsslote.drecelote,hsslote.cprovlote,
                         hsslote.ctpaglote,hsslote.ccomplote,hsslote.dcomplote,hsslote.cdesclote,
                         hsslote.cnotalote,hsslote.cgpaglote,
                         to_number(nvl(to_char(hsslote.drecelote,'DD'),'01')) dia,
                         nvl(cctb_conge,'S') cctb_conge,
                         finppre.nnumepres,finppre.nnumecppre,finppre.dpagappre,finppre.demisppre,
                         finpres.ccgc_pres,finpres.nnumeclapr,finpres.ccodipres,finpres.cpesspres,
                         finpres.cnomepres,finpres.cfconpres,finpres.catenpres, finpres.cgruppres,
                         finpres.ccredpres,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres,
                         solicitante.cgruppres grupo_solicitante,solicitante.credepres rede_solicitante, solicitante.ccredpres credenciamento_solicitante,
                         nnumepcon, fincpre.nfacacpre, 3 tipo,hsscont.nlocapres, hsslote.ccatelote,fincpre.nnumepacot,fincpre.ctpmncpre,
                         fincpre.nnumea550r
                    from hsscont,fincpre,hssconge,hsslote,finppre,finpres,finpres solicitante
                   where hsscont.nnumecont = conta.nnumecont
                     and conta.id_fincpre_origem is null
                     and hsscont.nnumecont = fincpre.nnumecont
                     and fincpre.ccodipmed is null
                     and fincpre.cnatucpre in ('M','E')
                     and fincpre.cato_cpre in ('R','E')
                     and fincpre.nnumeadpre is null
                     and fincpre.nnumelote = hsslote.nnumelote
                     and hsslote.cgpaglote <> 'R'
                     and hsslote.nnumeconge = hssconge.nnumeconge(+)
                     and fincpre.nnumeppre = finppre.nnumeppre
                     and finppre.nnumepres = finpres.nnumepres
                     and hsscont.nsolipres = solicitante.nnumepres(+)
                   union all
                  select hsscont.nnumeusua,hsscont.nnumetitu nnumetitu_cont,hsscont.nnumeclcon,
                         hsscont.dcriacont,hsscont.ccortcont,hsscont.datencont,hsscont.daltacont,
                         hsscont.cambucont,hsscont.csip_cont,hsscont.cdespcont,hsscont.ctipocont,
                         origem.nnumecont,to_char(null)ccodipmed,destino.nnumeppre,origem.nnumetaxa,
                         origem.nnumeglosa,origem.nnumecpre,origem.catoicpre,origem.nnumetcon,
                         origem.nnumemcon,origem.nnumemmcon,origem.cato_cpre ato,origem.cnatucpre,
                         round(destino.nvalocpre,2) hospitalar,0 honorarios,
                         to_char(null) cnomepmed,'<' ctipopmed,
                         hsslote.nnumeconge,hsslote.nnumelote,hsslote.nprotlote,hsslote.nnumeestab,
                         hsslote.cglosalote,finppre.dpagappre dprevlote,finppre.demisppre drecelote,hsslote.cprovlote,
                         hsslote.ctpaglote,to_char(decode(nvl(cdctbeven,ccevpconf),'E',finppre.demisppre,'U',Last_Day(finppre.demisppre),finppre.dpagappre),'mm/yyyy') ccomplote,
                         decode(nvl(cdctbeven,ccevpconf),'E',finppre.demisppre,'U',Last_Day(finppre.demisppre),finppre.dpagappre) dcomplote,hsslote.cdesclote,
                         hsslote.cnotalote,hsslote.cgpaglote,
                         to_number(nvl(to_char(finppre.demisppre,'DD'),'01')) dia,
                         nvl(cctb_conge,'S') cctb_conge,
                         finppre.nnumepres,finppre.nnumecppre,finppre.dpagappre,finppre.demisppre,
                         finpres.ccgc_pres,finpres.nnumeclapr,finpres.ccodipres,finpres.cpesspres,
                         finpres.cnomepres,finpres.cfconpres,finpres.catenpres, finpres.cgruppres,
                         finpres.ccredpres,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres,
                         solicitante.cgruppres grupo_solicitante,solicitante.credepres rede_solicitante, solicitante.ccredpres credenciamento_solicitante,
                         origem.nnumepcon, origem.nfacacpre, 3 tipo,hsscont.nlocapres, hsslote.ccatelote,origem.nnumepacot,origem.ctpmncpre,
                         origem.nnumea550r
                    from hsscont,fincpre origem,fincpre destino,finadpre,hssconge,hsslote,finppre,finpres,finpres solicitante,fineven, finconf
                   where hsscont.nnumecont = conta.nnumecont
                     and origem.nnumecpre = conta.id_fincpre_origem
                     and origem.nnumelote = hsslote.nnumelote
                     and hsslote.cgpaglote <> 'R'
                     and hsscont.nnumecont = origem.nnumecont
                     and origem.nnumecpre = finadpre.norigcpre
                     and origem.ccodipmed is null
                     and origem.cnatucpre in ('M','E')
                     and origem.cato_cpre in ('R','E')
                     and origem.nnumeadpre is null
                     and finadpre.nnumeadpre = destino.nnumeadpre
                     and hsslote.nnumeconge = hssconge.nnumeconge(+)
                     and destino.nnumeppre = finppre.nnumeppre
                     and finppre.nnumepres = finpres.nnumepres
                     and hsscont.nsolipres = solicitante.nnumepres(+)
                     and destino.nnumeeven = fineven.nnumeeven) loop

        v_dados.NNUMECONT                  := reg.NNUMECONT;
        v_dados.NNUMECONGE                 := reg.NNUMECONGE;
        v_dados.NNUMEUSUA                  := reg.NNUMEUSUA;
        v_dados.NNUMETITU_CONT             := reg.NNUMETITU_CONT;
        v_dados.CREDEPRES                  := reg.CREDEPRES;
        v_dados.CCGC_PRES                  := reg.CCGC_PRES;
        v_dados.DCRIACONT                  := reg.DCRIACONT;
        v_dados.CCORTCONT                  := reg.CCORTCONT;
        v_dados.DATENCONT                  := reg.DATENCONT;
        v_dados.DALTACONT                  := reg.DALTACONT;
        v_dados.DPREVLOTE                  := reg.DPREVLOTE;
        v_dados.DRECELOTE                  := reg.DRECELOTE;
        v_dados.CPROVLOTE                  := reg.CPROVLOTE;
        v_dados.HOSPITALAR                 := reg.HOSPITALAR;
        v_dados.HONORARIOS                 := reg.HONORARIOS;
        v_dados.NNUMEPRES                  := reg.NNUMEPRES;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CCOMPLOTE                  := reg.CCOMPLOTE;
        v_dados.CTIPOPMED                  := reg.CTIPOPMED;
        v_dados.DCOMPLOTE                  := reg.DCOMPLOTE;
        v_dados.CDESCLOTE                  := reg.CDESCLOTE;
        v_dados.DIA                        := reg.DIA;
        v_dados.CPESSPRES                  := reg.CPESSPRES;
        v_dados.CNOMEPRES                  := reg.CNOMEPRES;
        v_dados.NNUMELOTE                  := reg.NNUMELOTE;
        v_dados.NPROTLOTE                  := reg.NPROTLOTE;
        v_dados.CFCONPRES                  := reg.CFCONPRES;
        v_dados.CCODIPMED                  := reg.CCODIPMED;
        v_dados.CNOMEPMED                  := reg.CNOMEPMED;
        v_dados.ATO                        := reg.ATO;
        v_dados.DPAGAPPRE                  := reg.DPAGAPPRE;
        v_dados.DEMISPPRE                  := reg.DEMISPPRE;
        v_dados.NNUMEPPRE                  := reg.NNUMEPPRE;
        v_dados.CAMBUCONT                  := reg.CAMBUCONT;
        v_dados.CSIP_CONT                  := reg.CSIP_CONT;
        v_dados.CNOTALOTE                  := reg.CNOTALOTE;
        v_dados.CDESPCONT                  := reg.CDESPCONT;
        v_dados.NNUMEPCON                  := reg.NNUMEPCON;
        v_dados.NNUMETAXA                  := reg.NNUMETAXA;
        v_dados.TIPO                       := reg.TIPO;
        v_dados.CGPAGLOTE                  := reg.CGPAGLOTE;
        v_dados.NNUMEESTAB                 := reg.NNUMEESTAB;
        v_dados.CATENPRES                  := reg.CATENPRES;
        v_dados.CGRUPPRES                  := reg.CGRUPPRES;
        v_dados.CTIPOCONT                  := reg.CTIPOCONT;
        v_dados.NNUMEGLOSA                 := reg.NNUMEGLOSA;
        v_dados.CGLOSALOTE                 := reg.CGLOSALOTE;
        v_dados.NNUMECLCON                 := reg.NNUMECLCON;
        v_dados.CCREDPRES                  := reg.CCREDPRES;
        v_dados.CNATUCPRE                  := reg.CNATUCPRE;
        v_dados.GRUPO_SOLICITANTE          := reg.GRUPO_SOLICITANTE;
        v_dados.REDE_SOLICITANTE           := reg.REDE_SOLICITANTE;
        v_dados.CREDENCIAMENTO_SOLICITANTE := reg.CREDENCIAMENTO_SOLICITANTE;
        v_dados.NNUMECPPRE                 := reg.NNUMECPPRE;
        v_dados.NNUMECPRE                  := reg.NNUMECPRE;
        v_dados.CATOICPRE                  := reg.CATOICPRE;
        v_dados.CCTB_CONGE                 := reg.CCTB_CONGE;
        v_dados.CCODIPRES                  := reg.CCODIPRES;
        v_dados.NNUMECLAPR                 := reg.NNUMECLAPR;
        v_dados.NNUMETCON                  := reg.NNUMETCON;
        v_dados.NNUMEMCON                  := reg.NNUMEMCON;
        v_dados.NNUMEMMCON                 := reg.NNUMEMMCON;
        v_dados.NFACACPRE                  := reg.NFACACPRE;
        v_dados.NLOCAPRES                  := reg.NLOCAPRES;
        v_dados.CCATELOTE                  := reg.CCATELOTE;
        v_dados.NNUMEPACOT                 := reg.NNUMEPACOT;
        v_dados.CTPMNCPRE                  := reg.CTPMNCPRE;
        v_dados.NORIGCPRE                  := conta.id_fincpre_origem;
        v_dados.NNUMEA550R                 := reg.NNUMEA550R;
        pipe row (v_dados);
      end loop;

      -- Pagamento de medicamentos
      -- ctipopmed da view fica com '>'
      for reg in (select hsscont.nnumeusua,hsscont.nnumetitu nnumetitu_cont,hsscont.nnumeclcon,
                         hsscont.dcriacont,hsscont.ccortcont,hsscont.datencont,hsscont.daltacont,
                         hsscont.cambucont,hsscont.csip_cont,hsscont.cdespcont,hsscont.ctipocont,
                         fincpre.nnumecont,to_char(null) ccodipmed,fincpre.nnumeppre,fincpre.nnumetaxa,
                         fincpre.nnumeglosa,fincpre.nnumecpre,fincpre.catoicpre,fincpre.nnumetcon,
                         fincpre.nnumemcon,fincpre.nnumemmcon,fincpre.cato_cpre ato,fincpre.cnatucpre,
                         round(fincpre.nvalocpre,2) hospitalar,0 honorarios,
                         to_char(null) cnomepmed,'>' ctipopmed,
                         hsslote.nnumeconge,hsslote.nnumelote,hsslote.nprotlote,hsslote.nnumeestab,
                         hsslote.cglosalote,hsslote.dprevlote,hsslote.drecelote,hsslote.cprovlote,
                         hsslote.ctpaglote,hsslote.ccomplote,hsslote.dcomplote,hsslote.cdesclote,
                         hsslote.cnotalote,hsslote.cgpaglote,
                         to_number(nvl(to_char(hsslote.drecelote,'DD'),'01')) dia,
                         nvl(cctb_conge,'S') cctb_conge,
                         finppre.nnumepres,finppre.nnumecppre,finppre.dpagappre,finppre.demisppre,
                         finpres.ccgc_pres,finpres.nnumeclapr,finpres.ccodipres,finpres.cpesspres,
                         finpres.cnomepres,finpres.cfconpres,finpres.catenpres, finpres.cgruppres,
                         finpres.ccredpres,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres,
                         solicitante.cgruppres grupo_solicitante,solicitante.credepres rede_solicitante, solicitante.ccredpres credenciamento_solicitante,
                         nnumepcon, to_number(null) nfacacpre,4 tipo, hsscont.nlocapres, hsslote.ccatelote,fincpre.nnumepacot,fincpre.ctpmncpre,
                         fincpre.nnumea550r
                    from hsscont,fincpre,hsslote,hssconge,finppre,finpres,finpres solicitante
                   where hsscont.nnumecont = conta.nnumecont
                     and conta.id_fincpre_origem is null
                     and hsscont.nnumecont = fincpre.nnumecont
                     and fincpre.ccodipmed is null
                     and fincpre.cnatucpre = 'M'
                     and fincpre.cato_cpre = 'M'
                     and fincpre.nnumeadpre is null
                     and fincpre.nnumelote = hsslote.nnumelote
                     and hsslote.cgpaglote <> 'R'
                     and hsslote.nnumeconge = hssconge.nnumeconge(+)
                     and fincpre.nnumeppre = finppre.nnumeppre
                     and finppre.nnumepres = finpres.nnumepres
                     and hsscont.nsolipres = solicitante.nnumepres(+)
                   union all
                  select hsscont.nnumeusua,hsscont.nnumetitu nnumetitu_cont,hsscont.nnumeclcon,
                         hsscont.dcriacont,hsscont.ccortcont,hsscont.datencont,hsscont.daltacont,
                         hsscont.cambucont,hsscont.csip_cont,hsscont.cdespcont,hsscont.ctipocont,
                         origem.nnumecont,to_char(null) ccodipmed,destino.nnumeppre,origem.nnumetaxa,
                         origem.nnumeglosa,origem.nnumecpre,origem.catoicpre,origem.nnumetcon,
                         origem.nnumemcon,origem.nnumemmcon,origem.cato_cpre ato,origem.cnatucpre,
                         round(destino.nvalocpre,2) hospitalar,0 honorarios,
                         to_char(null) cnomepmed,'>' ctipopmed,
                         hsslote.nnumeconge,hsslote.nnumelote,hsslote.nprotlote,hsslote.nnumeestab,
                         hsslote.cglosalote,finppre.dpagappre dprevlote,finppre.demisppre drecelote,hsslote.cprovlote,
                         hsslote.ctpaglote,to_char(decode(nvl(cdctbeven,ccevpconf),'E',finppre.demisppre,'U',Last_Day(finppre.demisppre),finppre.dpagappre),'mm/yyyy') ccomplote,
                         decode(nvl(cdctbeven,ccevpconf),'E',finppre.demisppre,'U',Last_Day(finppre.demisppre),finppre.dpagappre) dcomplote,hsslote.cdesclote,
                         hsslote.cnotalote,hsslote.cgpaglote,
                         to_number(nvl(to_char(hsslote.drecelote,'DD'),'01')) dia,
                         nvl(cctb_conge,'S') cctb_conge,
                         finppre.nnumepres,finppre.nnumecppre,finppre.dpagappre,finppre.demisppre,
                         finpres.ccgc_pres,finpres.nnumeclapr,finpres.ccodipres,finpres.cpesspres,
                         finpres.cnomepres,finpres.cfconpres,finpres.catenpres, finpres.cgruppres,
                         finpres.ccredpres,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres,
                         solicitante.cgruppres grupo_solicitante,solicitante.credepres rede_solicitante, solicitante.ccredpres credenciamento_solicitante,
                         origem.nnumepcon, to_number(null) nfacacpre,4 tipo, hsscont.nlocapres, hsslote.ccatelote,origem.nnumepacot,origem.ctpmncpre,
                         origem.nnumea550r
                    from hsscont,fincpre origem,fincpre destino,finadpre,hssconge,hsslote,finppre,finpres,finpres solicitante,fineven, finconf
                   where hsscont.nnumecont = conta.nnumecont
                     and origem.nnumecpre = conta.id_fincpre_origem
                     and hsscont.nnumecont = origem.nnumecont
                     and origem.nnumecpre = finadpre.norigcpre
                     and origem.ccodipmed is null
                     and origem.cnatucpre = 'M'
                     and origem.cato_cpre = 'M'
                     and origem.nnumeadpre is null
                     and finadpre.nnumeadpre = destino.nnumeadpre
                     and origem.nnumelote = hsslote.nnumelote
                     and hsslote.cgpaglote <> 'R'
                     and hsslote.nnumeconge = hssconge.nnumeconge(+)
                     and destino.nnumeppre = finppre.nnumeppre
                     and finppre.nnumepres = finpres.nnumepres
                     and hsscont.nsolipres = solicitante.nnumepres(+)
                     and destino.nnumeeven = fineven.nnumeeven) loop

        v_dados.NNUMECONT                  := reg.NNUMECONT;
        v_dados.NNUMECONGE                 := reg.NNUMECONGE;
        v_dados.NNUMEUSUA                  := reg.NNUMEUSUA;
        v_dados.NNUMETITU_CONT             := reg.NNUMETITU_CONT;
        v_dados.CREDEPRES                  := reg.CREDEPRES;
        v_dados.CCGC_PRES                  := reg.CCGC_PRES;
        v_dados.DCRIACONT                  := reg.DCRIACONT;
        v_dados.CCORTCONT                  := reg.CCORTCONT;
        v_dados.DATENCONT                  := reg.DATENCONT;
        v_dados.DALTACONT                  := reg.DALTACONT;
        v_dados.DPREVLOTE                  := reg.DPREVLOTE;
        v_dados.DRECELOTE                  := reg.DRECELOTE;
        v_dados.CPROVLOTE                  := reg.CPROVLOTE;
        v_dados.HOSPITALAR                 := reg.HOSPITALAR;
        v_dados.HONORARIOS                 := reg.HONORARIOS;
        v_dados.NNUMEPRES                  := reg.NNUMEPRES;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CCOMPLOTE                  := reg.CCOMPLOTE;
        v_dados.CTIPOPMED                  := reg.CTIPOPMED;
        v_dados.DCOMPLOTE                  := reg.DCOMPLOTE;
        v_dados.CDESCLOTE                  := reg.CDESCLOTE;
        v_dados.DIA                        := reg.DIA;
        v_dados.CPESSPRES                  := reg.CPESSPRES;
        v_dados.CNOMEPRES                  := reg.CNOMEPRES;
        v_dados.NNUMELOTE                  := reg.NNUMELOTE;
        v_dados.NPROTLOTE                  := reg.NPROTLOTE;
        v_dados.CFCONPRES                  := reg.CFCONPRES;
        v_dados.CCODIPMED                  := reg.CCODIPMED;
        v_dados.CNOMEPMED                  := reg.CNOMEPMED;
        v_dados.ATO                        := reg.ATO;
        v_dados.DPAGAPPRE                  := reg.DPAGAPPRE;
        v_dados.DEMISPPRE                  := reg.DEMISPPRE;
        v_dados.NNUMEPPRE                  := reg.NNUMEPPRE;
        v_dados.CAMBUCONT                  := reg.CAMBUCONT;
        v_dados.CSIP_CONT                  := reg.CSIP_CONT;
        v_dados.CNOTALOTE                  := reg.CNOTALOTE;
        v_dados.CDESPCONT                  := reg.CDESPCONT;
        v_dados.NNUMEPCON                  := reg.NNUMEPCON;
        v_dados.NNUMETAXA                  := reg.NNUMETAXA;
        v_dados.TIPO                       := reg.TIPO;
        v_dados.CGPAGLOTE                  := reg.CGPAGLOTE;
        v_dados.NNUMEESTAB                 := reg.NNUMEESTAB;
        v_dados.CATENPRES                  := reg.CATENPRES;
        v_dados.CGRUPPRES                  := reg.CGRUPPRES;
        v_dados.CTIPOCONT                  := reg.CTIPOCONT;
        v_dados.NNUMEGLOSA                 := reg.NNUMEGLOSA;
        v_dados.CGLOSALOTE                 := reg.CGLOSALOTE;
        v_dados.NNUMECLCON                 := reg.NNUMECLCON;
        v_dados.CCREDPRES                  := reg.CCREDPRES;
        v_dados.CNATUCPRE                  := reg.CNATUCPRE;
        v_dados.GRUPO_SOLICITANTE          := reg.GRUPO_SOLICITANTE;
        v_dados.REDE_SOLICITANTE           := reg.REDE_SOLICITANTE;
        v_dados.CREDENCIAMENTO_SOLICITANTE := reg.CREDENCIAMENTO_SOLICITANTE;
        v_dados.NNUMECPPRE                 := reg.NNUMECPPRE;
        v_dados.NNUMECPRE                  := reg.NNUMECPRE;
        v_dados.CATOICPRE                  := reg.CATOICPRE;
        v_dados.CCTB_CONGE                 := reg.CCTB_CONGE;
        v_dados.CCODIPRES                  := reg.CCODIPRES;
        v_dados.NNUMECLAPR                 := reg.NNUMECLAPR;
        v_dados.NNUMETCON                  := reg.NNUMETCON;
        v_dados.NNUMEMCON                  := reg.NNUMEMCON;
        v_dados.NNUMEMMCON                 := reg.NNUMEMMCON;
        v_dados.NFACACPRE                  := reg.NFACACPRE;
        v_dados.NLOCAPRES                  := reg.NLOCAPRES;
        v_dados.CCATELOTE                  := reg.CCATELOTE;
        v_dados.NNUMEPACOT                 := reg.NNUMEPACOT;
        v_dados.CTPMNCPRE                  := reg.CTPMNCPRE;
        v_dados.NORIGCPRE                  := conta.id_fincpre_origem;
        v_dados.NNUMEA550R                 := reg.NNUMEA550R;
        pipe row (v_dados);
      end loop;

      -- Glosa de produtos / serviços não cadastrados e/ou não detalhados
      for reg in (select hsscont.nnumeusua,hsscont.nnumetitu nnumetitu_cont,hsscont.nnumeclcon,
                         hsscont.dcriacont,hsscont.ccortcont,hsscont.datencont,hsscont.daltacont,
                         hsscont.cambucont,hsscont.csip_cont,hsscont.cdespcont,hsscont.ctipocont,
                         fincpre.nnumecont,to_char(null) ccodipmed,fincpre.nnumeppre,fincpre.nnumetaxa,
                         fincpre.nnumeglosa,fincpre.nnumecpre,fincpre.catoicpre,fincpre.nnumetcon,
                         fincpre.nnumemcon,fincpre.nnumemmcon,fincpre.cato_cpre ato,fincpre.cnatucpre,
                        round(fincpre.nvalocpre,2) hospitalar,0 honorarios,
                         to_char(null) cnomepmed,'>' ctipopmed,
                        hsslote.nnumeconge,hsslote.nnumelote,hsslote.nprotlote,hsslote.nnumeestab,
                         hsslote.cglosalote,hsslote.dprevlote,hsslote.drecelote,hsslote.cprovlote,
                         hsslote.ctpaglote,hsslote.ccomplote,hsslote.dcomplote,hsslote.cdesclote,
                         hsslote.cnotalote,hsslote.cgpaglote,
                         to_number(nvl(to_char(hsslote.drecelote,'DD'),'01')) dia,
                         nvl(cctb_conge,'S') cctb_conge,
                         finppre.nnumepres,finppre.nnumecppre,finppre.dpagappre,finppre.demisppre,
                         finpres.ccgc_pres,finpres.nnumeclapr,finpres.ccodipres,finpres.cpesspres,
                         finpres.cnomepres,finpres.cfconpres,finpres.catenpres, finpres.cgruppres,
                         finpres.ccredpres,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres,
                         solicitante.cgruppres grupo_solicitante,solicitante.credepres rede_solicitante, solicitante.ccredpres credenciamento_solicitante,
                        nnumepcon, to_number(null) nfacacpre,4 tipo, hsscont.nlocapres, hsslote.ccatelote,fincpre.nnumepacot,fincpre.ctpmncpre
                   from hsslote,fincpre,hsscont,finppre,finpres,finpres solicitante, hssconge
                  where hsscont.nnumecont = conta.nnumecont
                    and hsslote.cglosalote = '3'
                    and hsslote.cgpaglote <> 'R'
                    and hsslote.nnumelote = fincpre.nnumelote
                    and fincpre.nnumecont = hsscont.nnumecont
                    and fincpre.nnumeppre = finppre.nnumeppre
                    and fincpre.nnumepcon  is null
                    and fincpre.nnumemcon  is null
                    and fincpre.nnumemmcon is null
                    and fincpre.nnumetaxa  is null
                    and fincpre.nnumeglosa is not null
                    and fincpre.cnatucpre = 'P'
                    and fincpre.cato_cpre = 'M'
                    and fincpre.nnumeadpre is null
                    and finppre.nnumepres = finpres.nnumepres
                    and hsslote.nnumeconge = hssconge.nnumeconge(+)
                    and hsscont.nsolipres = solicitante.nnumepres(+)) loop

        v_dados.NNUMECONT                  := reg.NNUMECONT;
        v_dados.NNUMECONGE                 := reg.NNUMECONGE;
        v_dados.NNUMEUSUA                  := reg.NNUMEUSUA;
        v_dados.NNUMETITU_CONT             := reg.NNUMETITU_CONT;
        v_dados.CREDEPRES                  := reg.CREDEPRES;
        v_dados.CCGC_PRES                  := reg.CCGC_PRES;
        v_dados.DCRIACONT                  := reg.DCRIACONT;
        v_dados.CCORTCONT                  := reg.CCORTCONT;
        v_dados.DATENCONT                  := reg.DATENCONT;
        v_dados.DALTACONT                  := reg.DALTACONT;
        v_dados.DPREVLOTE                  := reg.DPREVLOTE;
        v_dados.DRECELOTE                  := reg.DRECELOTE;
        v_dados.CPROVLOTE                  := reg.CPROVLOTE;
        v_dados.HOSPITALAR                 := reg.HOSPITALAR;
        v_dados.HONORARIOS                 := reg.HONORARIOS;
        v_dados.NNUMEPRES                  := reg.NNUMEPRES;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CCOMPLOTE                  := reg.CCOMPLOTE;
        v_dados.CTIPOPMED                  := reg.CTIPOPMED;
        v_dados.DCOMPLOTE                  := reg.DCOMPLOTE;
        v_dados.CDESCLOTE                  := reg.CDESCLOTE;
        v_dados.DIA                        := reg.DIA;
        v_dados.CPESSPRES                  := reg.CPESSPRES;
        v_dados.CNOMEPRES                  := reg.CNOMEPRES;
        v_dados.NNUMELOTE                  := reg.NNUMELOTE;
        v_dados.NPROTLOTE                  := reg.NPROTLOTE;
        v_dados.CFCONPRES                  := reg.CFCONPRES;
        v_dados.CCODIPMED                  := reg.CCODIPMED;
        v_dados.CNOMEPMED                  := reg.CNOMEPMED;
        v_dados.ATO                        := reg.ATO;
        v_dados.DPAGAPPRE                  := reg.DPAGAPPRE;
        v_dados.DEMISPPRE                  := reg.DEMISPPRE;
        v_dados.NNUMEPPRE                  := reg.NNUMEPPRE;
        v_dados.CAMBUCONT                  := reg.CAMBUCONT;
        v_dados.CSIP_CONT                  := reg.CSIP_CONT;
        v_dados.CNOTALOTE                  := reg.CNOTALOTE;
        v_dados.CDESPCONT                  := reg.CDESPCONT;
        v_dados.NNUMEPCON                  := reg.NNUMEPCON;
        v_dados.NNUMETAXA                  := reg.NNUMETAXA;
        v_dados.TIPO                       := reg.TIPO;
        v_dados.CGPAGLOTE                  := reg.CGPAGLOTE;
        v_dados.NNUMEESTAB                 := reg.NNUMEESTAB;
        v_dados.CATENPRES                  := reg.CATENPRES;
        v_dados.CGRUPPRES                  := reg.CGRUPPRES;
        v_dados.CTIPOCONT                  := reg.CTIPOCONT;
        v_dados.NNUMEGLOSA                 := reg.NNUMEGLOSA;
        v_dados.CGLOSALOTE                 := reg.CGLOSALOTE;
        v_dados.NNUMECLCON                 := reg.NNUMECLCON;
        v_dados.CCREDPRES                  := reg.CCREDPRES;
        v_dados.CNATUCPRE                  := reg.CNATUCPRE;
        v_dados.GRUPO_SOLICITANTE          := reg.GRUPO_SOLICITANTE;
        v_dados.REDE_SOLICITANTE           := reg.REDE_SOLICITANTE;
        v_dados.CREDENCIAMENTO_SOLICITANTE := reg.CREDENCIAMENTO_SOLICITANTE;
        v_dados.NNUMECPPRE                 := reg.NNUMECPPRE;
        v_dados.NNUMECPRE                  := reg.NNUMECPRE;
        v_dados.CATOICPRE                  := reg.CATOICPRE;
        v_dados.CCTB_CONGE                 := reg.CCTB_CONGE;
        v_dados.CCODIPRES                  := reg.CCODIPRES;
        v_dados.NNUMECLAPR                 := reg.NNUMECLAPR;
        v_dados.NNUMETCON                  := reg.NNUMETCON;
        v_dados.NNUMEMCON                  := reg.NNUMEMCON;
        v_dados.NNUMEMMCON                 := reg.NNUMEMMCON;
        v_dados.NFACACPRE                  := reg.NFACACPRE;
        v_dados.NLOCAPRES                  := reg.NLOCAPRES;
        v_dados.CCATELOTE                  := reg.CCATELOTE;
        v_dados.NNUMEPACOT                 := reg.NNUMEPACOT;
        v_dados.CTPMNCPRE                  := reg.CTPMNCPRE;
        v_dados.NORIGCPRE                  := conta.id_fincpre_origem;
        pipe row (v_dados);
   end loop;
  end loop;

    --Registros que são referente a reembolso , caso não tenha não efetuar o SQL.
    for conta in (select hsscont.nnumecont, hsscont.nnumeusua, hsscont.datencont,hsscont.nlocapres, hsslote.dcomplote
                    from hsscont, hsslote
                   where p_Quadro is null
                     and p_IdConta is not null
                     and hsscont.nnumecont = p_IdConta
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.cgpaglote = 'R'
                  union all
                  select hsscont.nnumecont, hsscont.nnumeusua, hsscont.datencont,hsscont.nlocapres, hsslote.dcomplote
                    from hsscont, hsslote
                   where p_Quadro = '0'
                     and ((hsscont.nnumecont = p_IdConta) or (p_IdConta is null))
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.cgpaglote = 'R'
                     and hsslote.dcomplote >= p_DataInicio
                     and hsslote.dcomplote < p_DataFim +1) loop

      v_habitual := beneficiario.fun_usuario_habitual(conta.nnumeusua,conta.dcomplote,conta.nlocapres);

      -- Reembolso de usuarios
      -- pagamento de honorarios medicos
      -- observar join com hsspmed
      -- ctipopmed da view vem diretamente da ctipopmed da hsspmed
      for reg in (select hsscont.nnumeusua,hsscont.nnumetitu nnumetitu_cont,hsscont.nnumeclcon,
                         hsscont.dcriacont,hsscont.ccortcont,hsscont.datencont,hsscont.daltacont,
                         hsscont.cambucont,hsscont.csip_cont,hsscont.cdespcont,hsscont.ctipocont,
                         hsspcon.nnumecont,hsspcon.ccodipmed,0 nnumeppre,to_number(null) nnumetaxa,
                         to_number(null) nnumeglosa,to_number(null) nnumecpre,to_char(null) catoicpre,to_number(null) nnumetcon,
                         to_number(null) nnumemcon,to_number(null) nnumemmcon,'P' ato,'R' cnatucpre,
                         0 hospitalar, round( nvl(nciruhono,0) + nvl(naneshono,0) + nvl(nauxahono,0) + nvl(nprimhono,0) +
                                              nvl(nseguhono,0) + nvl(nterchono,0) + nvl(nquarhono,0) +
                                              nvl(ninsthono,0) + nvl(ncuoppcon,0) + nvl(nvfilpcon,0) ,2) honorarios,
                         hsspmed.cnomepmed,hsspmed.ctipopmed,
                         nvl(hsslote.nnumeconge,hsstitu.nnumeconge) nnumeconge,hsslote.nnumelote,hsslote.nprotlote,hsslote.nnumeestab,
                         hsslote.cglosalote,hsslote.dprevlote,hsslote.drecelote,hsslote.cprovlote,
                         hsslote.ctpaglote,hsslote.ccomplote,hsslote.dcomplote,hsslote.cdesclote,
                         hsslote.cnotalote,hsslote.cgpaglote,
                         to_number(nvl(to_char(hsslote.drecelote,'DD'),'01')) dia,
                         nvl((select cctb_conge from hssconge where nnumeconge = nvl(hsslote.nnumeconge,hsstitu.nnumeconge)),'S') cctb_conge,
                         hsscont.nnumepres,to_number(null) nnumecppre,hsslote.dprevlote dpagappre, hsslote.drecelote demisppre,
                         finpres.ccgc_pres,finpres.nnumeclapr,finpres.ccodipres,'F' cpesspres,
                         'REEMBOLSO DE USUARIOS' cnomepres,'P' cfconpres,'1' catenpres, 'M' cgruppres,
                         finpres.ccredpres,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres,
                         solicitante.cgruppres grupo_solicitante,solicitante.credepres rede_solicitante, solicitante.ccredpres credenciamento_solicitante,
                         hsspcon.nnumepcon, to_number(null) nfacacpre,5 tipo, hsscont.nlocapres, hsslote.ccatelote,to_number(null) nnumepacot,to_char(null) ctpmncpre
                    from hsscont,hsslote,hsspcon,hsspmed,hssusua,hsstitu,finpres,finpres solicitante
                   where hsscont.nnumecont = conta.nnumecont
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.cgpaglote = 'R'
                     and hsscont.nnumecont = hsspcon.nnumecont
                     and hsspcon.ccodipmed = hsspmed.ccodipmed
                     and hsscont.nnumeusua = hssusua.nnumeusua
                     and hssusua.nnumetitu = hsstitu.nnumetitu
                     and hsscont.nnumepres = finpres.nnumepres
                     and hsscont.nsolipres = solicitante.nnumepres(+)) loop

        v_dados.NNUMECONT                  := reg.NNUMECONT;
        v_dados.NNUMECONGE                 := reg.NNUMECONGE;
        v_dados.NNUMEUSUA                  := reg.NNUMEUSUA;
        v_dados.NNUMETITU_CONT             := reg.NNUMETITU_CONT;
        v_dados.CREDEPRES                  := reg.CREDEPRES;
        v_dados.CCGC_PRES                  := reg.CCGC_PRES;
        v_dados.DCRIACONT                  := reg.DCRIACONT;
        v_dados.CCORTCONT                  := reg.CCORTCONT;
        v_dados.DATENCONT                  := reg.DATENCONT;
        v_dados.DALTACONT                  := reg.DALTACONT;
        v_dados.DPREVLOTE                  := reg.DPREVLOTE;
        v_dados.DRECELOTE                  := reg.DRECELOTE;
        v_dados.CPROVLOTE                  := reg.CPROVLOTE;
        v_dados.HOSPITALAR                 := reg.HOSPITALAR;
        v_dados.HONORARIOS                 := reg.HONORARIOS;
        v_dados.NNUMEPRES                  := reg.NNUMEPRES;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CCOMPLOTE                  := reg.CCOMPLOTE;
        v_dados.CTIPOPMED                  := reg.CTIPOPMED;
        v_dados.DCOMPLOTE                  := reg.DCOMPLOTE;
        v_dados.CDESCLOTE                  := reg.CDESCLOTE;
        v_dados.DIA                        := reg.DIA;
        v_dados.CPESSPRES                  := reg.CPESSPRES;
        v_dados.CNOMEPRES                  := reg.CNOMEPRES;
        v_dados.NNUMELOTE                  := reg.NNUMELOTE;
        v_dados.NPROTLOTE                  := reg.NPROTLOTE;
        v_dados.CFCONPRES                  := reg.CFCONPRES;
        v_dados.CCODIPMED                  := reg.CCODIPMED;
        v_dados.CNOMEPMED                  := reg.CNOMEPMED;
        v_dados.ATO                        := reg.ATO;
        v_dados.DPAGAPPRE                  := reg.DPAGAPPRE;
        v_dados.DEMISPPRE                  := reg.DEMISPPRE;
        v_dados.NNUMEPPRE                  := reg.NNUMEPPRE;
        v_dados.CAMBUCONT                  := reg.CAMBUCONT;
        v_dados.CSIP_CONT                  := reg.CSIP_CONT;
        v_dados.CNOTALOTE                  := reg.CNOTALOTE;
        v_dados.CDESPCONT                  := reg.CDESPCONT;
        v_dados.NNUMEPCON                  := reg.NNUMEPCON;
        v_dados.NNUMETAXA                  := reg.NNUMETAXA;
        v_dados.TIPO                       := reg.TIPO;
        v_dados.CGPAGLOTE                  := reg.CGPAGLOTE;
        v_dados.NNUMEESTAB                 := reg.NNUMEESTAB;
        v_dados.CATENPRES                  := reg.CATENPRES;
        v_dados.CGRUPPRES                  := reg.CGRUPPRES;
        v_dados.CTIPOCONT                  := reg.CTIPOCONT;
        v_dados.NNUMEGLOSA                 := reg.NNUMEGLOSA;
        v_dados.CGLOSALOTE                 := reg.CGLOSALOTE;
        v_dados.NNUMECLCON                 := reg.NNUMECLCON;
        v_dados.CCREDPRES                  := reg.CCREDPRES;
        v_dados.CNATUCPRE                  := reg.CNATUCPRE;
        v_dados.GRUPO_SOLICITANTE          := reg.GRUPO_SOLICITANTE;
        v_dados.REDE_SOLICITANTE           := reg.REDE_SOLICITANTE;
        v_dados.CREDENCIAMENTO_SOLICITANTE := reg.CREDENCIAMENTO_SOLICITANTE;
        v_dados.NNUMECPPRE                 := reg.NNUMECPPRE;
        v_dados.NNUMECPRE                  := reg.NNUMECPRE;
        v_dados.CATOICPRE                  := reg.CATOICPRE;
        v_dados.CCTB_CONGE                 := reg.CCTB_CONGE;
        v_dados.CCODIPRES                  := reg.CCODIPRES;
        v_dados.NNUMECLAPR                 := reg.NNUMECLAPR;
        v_dados.NNUMETCON                  := reg.NNUMETCON;
        v_dados.NNUMEMCON                  := reg.NNUMEMCON;
        v_dados.NNUMEMMCON                 := reg.NNUMEMMCON;
        v_dados.NFACACPRE                  := reg.NFACACPRE;
        v_dados.NLOCAPRES                  := reg.NLOCAPRES;
        v_dados.CCATELOTE                  := reg.CCATELOTE;
        v_dados.NNUMEPACOT                 := reg.NNUMEPACOT;
        v_dados.CTPMNCPRE                  := reg.CTPMNCPRE;
        pipe row (v_dados);
      end loop;

      -- Reembolso de usuarios
      -- Pagamento de materiais
      -- ctipopmed da view fica com '<'
      for reg in (select hsscont.nnumeusua,hsscont.nnumetitu nnumetitu_cont,hsscont.nnumeclcon,
                         hsscont.dcriacont,hsscont.ccortcont,hsscont.datencont,hsscont.daltacont,
                         hsscont.cambucont,hsscont.csip_cont,hsscont.cdespcont,hsscont.ctipocont,
                         hsscont.nnumecont,to_char(null) ccodipmed,0 nnumeppre,to_number(null) nnumetaxa,
                         to_number(null) nnumeglosa,to_number(null) nnumecpre,to_char(null) catoicpre,to_number(null) nnumetcon,
                         to_number(null) nnumemcon,to_number(null) nnumemmcon,'MTS' ato,'R' cnatucpre,
                         total_materiais(hsscont.nnumecont) hospitalar,0 honorarios,
                         to_number(null) cnomepmed,'<' ctipopmed,
                         nvl(hsslote.nnumeconge,hsstitu.nnumeconge) nnumeconge,hsslote.nnumelote,hsslote.nprotlote,hsslote.nnumeestab,
                         hsslote.cglosalote,hsslote.dprevlote,hsslote.drecelote,hsslote.cprovlote,
                         hsslote.ctpaglote,hsslote.ccomplote,hsslote.dcomplote,hsslote.cdesclote,
                         hsslote.cnotalote,hsslote.cgpaglote,
                         to_number(nvl(to_char(hsslote.drecelote,'DD'),'01')) dia,
                         nvl((select cctb_conge from hssconge where nnumeconge = nvl(hsslote.nnumeconge,hsstitu.nnumeconge)),'S') cctb_conge,
                         hsscont.nnumepres,to_number(null) nnumecppre,hsslote.dprevlote dpagappre, hsslote.drecelote demisppre,
                         finpres.ccgc_pres,finpres.nnumeclapr,finpres.ccodipres,'F' cpesspres,
                         'REEMBOLSO DE USUARIOS' cnomepres,'P' cfconpres,'1' catenpres, 'M' cgruppres,
                         finpres.ccredpres,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres,
                         solicitante.cgruppres grupo_solicitante,solicitante.credepres rede_solicitante, solicitante.ccredpres credenciamento_solicitante,
                         to_number(null) nnumepcon, to_number(null) nfacacpre,6 tipo, hsscont.nlocapres, hsslote.ccatelote,to_number(null) nnumepacot,to_char(null) ctpmncpre
                    from hsscont,hsslote,hssusua,hsstitu,finpres,finpres solicitante
                   where hsscont.nnumecont = conta.nnumecont
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.cgpaglote = 'R'
                     and hsscont.nnumeusua = hssusua.nnumeusua
                     and hssusua.nnumetitu = hsstitu.nnumetitu
                     and hsscont.nnumepres = finpres.nnumepres
                     and hsscont.nsolipres = solicitante.nnumepres(+)) loop

        v_dados.NNUMECONT                  := reg.NNUMECONT;
        v_dados.NNUMECONGE                 := reg.NNUMECONGE;
        v_dados.NNUMEUSUA                  := reg.NNUMEUSUA;
        v_dados.NNUMETITU_CONT             := reg.NNUMETITU_CONT;
        v_dados.CREDEPRES                  := reg.CREDEPRES;
        v_dados.CCGC_PRES                  := reg.CCGC_PRES;
        v_dados.DCRIACONT                  := reg.DCRIACONT;
        v_dados.CCORTCONT                  := reg.CCORTCONT;
        v_dados.DATENCONT                  := reg.DATENCONT;
        v_dados.DALTACONT                  := reg.DALTACONT;
        v_dados.DPREVLOTE                  := reg.DPREVLOTE;
        v_dados.DRECELOTE                  := reg.DRECELOTE;
        v_dados.CPROVLOTE                  := reg.CPROVLOTE;
        v_dados.HOSPITALAR                 := reg.HOSPITALAR;
        v_dados.HONORARIOS                 := reg.HONORARIOS;
        v_dados.NNUMEPRES                  := reg.NNUMEPRES;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CCOMPLOTE                  := reg.CCOMPLOTE;
        v_dados.CTIPOPMED                  := reg.CTIPOPMED;
        v_dados.DCOMPLOTE                  := reg.DCOMPLOTE;
        v_dados.CDESCLOTE                  := reg.CDESCLOTE;
        v_dados.DIA                        := reg.DIA;
        v_dados.CPESSPRES                  := reg.CPESSPRES;
        v_dados.CNOMEPRES                  := reg.CNOMEPRES;
        v_dados.NNUMELOTE                  := reg.NNUMELOTE;
        v_dados.NPROTLOTE                  := reg.NPROTLOTE;
        v_dados.CFCONPRES                  := reg.CFCONPRES;
        v_dados.CCODIPMED                  := reg.CCODIPMED;
        v_dados.CNOMEPMED                  := reg.CNOMEPMED;
        v_dados.ATO                        := reg.ATO;
        v_dados.DPAGAPPRE                  := reg.DPAGAPPRE;
        v_dados.DEMISPPRE                  := reg.DEMISPPRE;
        v_dados.NNUMEPPRE                  := reg.NNUMEPPRE;
        v_dados.CAMBUCONT                  := reg.CAMBUCONT;
        v_dados.CSIP_CONT                  := reg.CSIP_CONT;
        v_dados.CNOTALOTE                  := reg.CNOTALOTE;
        v_dados.CDESPCONT                  := reg.CDESPCONT;
        v_dados.NNUMEPCON                  := reg.NNUMEPCON;
        v_dados.NNUMETAXA                  := reg.NNUMETAXA;
        v_dados.TIPO                       := reg.TIPO;
        v_dados.CGPAGLOTE                  := reg.CGPAGLOTE;
        v_dados.NNUMEESTAB                 := reg.NNUMEESTAB;
        v_dados.CATENPRES                  := reg.CATENPRES;
        v_dados.CGRUPPRES                  := reg.CGRUPPRES;
        v_dados.CTIPOCONT                  := reg.CTIPOCONT;
        v_dados.NNUMEGLOSA                 := reg.NNUMEGLOSA;
        v_dados.CGLOSALOTE                 := reg.CGLOSALOTE;
        v_dados.NNUMECLCON                 := reg.NNUMECLCON;
        v_dados.CCREDPRES                  := reg.CCREDPRES;
        v_dados.CNATUCPRE                  := reg.CNATUCPRE;
        v_dados.GRUPO_SOLICITANTE          := reg.GRUPO_SOLICITANTE;
        v_dados.REDE_SOLICITANTE           := reg.REDE_SOLICITANTE;
        v_dados.CREDENCIAMENTO_SOLICITANTE := reg.CREDENCIAMENTO_SOLICITANTE;
        v_dados.NNUMECPPRE                 := reg.NNUMECPPRE;
        v_dados.NNUMECPRE                  := reg.NNUMECPRE;
        v_dados.CATOICPRE                  := reg.CATOICPRE;
        v_dados.CCTB_CONGE                 := reg.CCTB_CONGE;
        v_dados.CCODIPRES                  := reg.CCODIPRES;
        v_dados.NNUMECLAPR                 := reg.NNUMECLAPR;
        v_dados.NNUMETCON                  := reg.NNUMETCON;
        v_dados.NNUMEMCON                  := reg.NNUMEMCON;
        v_dados.NNUMEMMCON                 := reg.NNUMEMMCON;
        v_dados.NFACACPRE                  := reg.NFACACPRE;
        v_dados.NLOCAPRES                  := reg.NLOCAPRES;
        v_dados.CCATELOTE                  := reg.CCATELOTE;
        v_dados.NNUMEPACOT                 := reg.NNUMEPACOT;
        v_dados.CTPMNCPRE                  := reg.CTPMNCPRE;
        pipe row (v_dados);
      end loop;

      -- Reembolso de usuarios
      -- Pagamento de medicamentos
      -- ctipopmed da view fica com '>'
      for reg in (select hsscont.nnumeusua,hsscont.nnumetitu nnumetitu_cont,hsscont.nnumeclcon,
                         hsscont.dcriacont,hsscont.ccortcont,hsscont.datencont,hsscont.daltacont,
                         hsscont.cambucont,hsscont.csip_cont,hsscont.cdespcont,hsscont.ctipocont,
                         hsscont.nnumecont,to_char(null) ccodipmed,0 nnumeppre,to_number(null) nnumetaxa,
                         to_number(null) nnumeglosa,to_number(null) nnumecpre,to_char(null) catoicpre,to_number(null) nnumetcon,
                         to_number(null) nnumemcon,to_number(null) nnumemmcon,'MTS' ato,'R' cnatucpre,
                         total_medicamentos(hsscont.nnumecont) hospitalar,0 honorarios,
                         to_number(null) cnomepmed,'>' ctipopmed,
                         nvl(hsslote.nnumeconge,hsstitu.nnumeconge) nnumeconge,hsslote.nnumelote,hsslote.nprotlote,hsslote.nnumeestab,
                         hsslote.cglosalote,hsslote.dprevlote,hsslote.drecelote,hsslote.cprovlote,
                         hsslote.ctpaglote,hsslote.ccomplote,hsslote.dcomplote,hsslote.cdesclote,
                         hsslote.cnotalote,hsslote.cgpaglote,
                         to_number(nvl(to_char(hsslote.drecelote,'DD'),'01')) dia,
                         nvl((select cctb_conge from hssconge where nnumeconge = nvl(hsslote.nnumeconge,hsstitu.nnumeconge)),'S') cctb_conge,
                         hsscont.nnumepres,to_number(null) nnumecppre,hsslote.dprevlote dpagappre, hsslote.drecelote demisppre,
                         finpres.ccgc_pres,finpres.nnumeclapr,finpres.ccodipres,'F' cpesspres,
                         'REEMBOLSO DE USUARIOS' cnomepres,'P' cfconpres,'1' catenpres, 'M' cgruppres,
                         finpres.ccredpres,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres,
                         solicitante.cgruppres grupo_solicitante,solicitante.credepres rede_solicitante, solicitante.ccredpres credenciamento_solicitante,
                         to_number(null) nnumepcon, to_number(null) nfacacpre,7 tipo, hsscont.nlocapres, hsslote.ccatelote,to_number(null) nnumepacot, to_char(null) ctpmncpre
                    from hsscont,hsslote,hssusua,hsstitu,finpres,finpres solicitante
                   where hsscont.nnumecont = conta.nnumecont
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.cgpaglote = 'R'
                     and hsscont.nnumeusua = hssusua.nnumeusua
                     and hssusua.nnumetitu = hsstitu.nnumetitu
                     and hsscont.nnumepres = finpres.nnumepres
                     and hsscont.nsolipres = solicitante.nnumepres(+)) loop

        v_dados.NNUMECONT                  := reg.NNUMECONT;
        v_dados.NNUMECONGE                 := reg.NNUMECONGE;
        v_dados.NNUMEUSUA                  := reg.NNUMEUSUA;
        v_dados.NNUMETITU_CONT             := reg.NNUMETITU_CONT;
        v_dados.CREDEPRES                  := reg.CREDEPRES;
        v_dados.CCGC_PRES                  := reg.CCGC_PRES;
        v_dados.DCRIACONT                  := reg.DCRIACONT;
        v_dados.CCORTCONT                  := reg.CCORTCONT;
        v_dados.DATENCONT                  := reg.DATENCONT;
        v_dados.DALTACONT                  := reg.DALTACONT;
        v_dados.DPREVLOTE                  := reg.DPREVLOTE;
        v_dados.DRECELOTE                  := reg.DRECELOTE;
        v_dados.CPROVLOTE                  := reg.CPROVLOTE;
        v_dados.HOSPITALAR                 := reg.HOSPITALAR;
        v_dados.HONORARIOS                 := reg.HONORARIOS;
        v_dados.NNUMEPRES                  := reg.NNUMEPRES;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CCOMPLOTE                  := reg.CCOMPLOTE;
        v_dados.CTIPOPMED                  := reg.CTIPOPMED;
        v_dados.DCOMPLOTE                  := reg.DCOMPLOTE;
        v_dados.CDESCLOTE                  := reg.CDESCLOTE;
        v_dados.DIA                        := reg.DIA;
        v_dados.CPESSPRES                  := reg.CPESSPRES;
        v_dados.CNOMEPRES                  := reg.CNOMEPRES;
        v_dados.NNUMELOTE                  := reg.NNUMELOTE;
        v_dados.NPROTLOTE                  := reg.NPROTLOTE;
        v_dados.CFCONPRES                  := reg.CFCONPRES;
        v_dados.CCODIPMED                  := reg.CCODIPMED;
        v_dados.CNOMEPMED                  := reg.CNOMEPMED;
        v_dados.ATO                        := reg.ATO;
        v_dados.DPAGAPPRE                  := reg.DPAGAPPRE;
        v_dados.DEMISPPRE                  := reg.DEMISPPRE;
        v_dados.NNUMEPPRE                  := reg.NNUMEPPRE;
        v_dados.CAMBUCONT                  := reg.CAMBUCONT;
        v_dados.CSIP_CONT                  := reg.CSIP_CONT;
        v_dados.CNOTALOTE                  := reg.CNOTALOTE;
        v_dados.CDESPCONT                  := reg.CDESPCONT;
        v_dados.NNUMEPCON                  := reg.NNUMEPCON;
        v_dados.NNUMETAXA                  := reg.NNUMETAXA;
        v_dados.TIPO                       := reg.TIPO;
        v_dados.CGPAGLOTE                  := reg.CGPAGLOTE;
        v_dados.NNUMEESTAB                 := reg.NNUMEESTAB;
        v_dados.CATENPRES                  := reg.CATENPRES;
        v_dados.CGRUPPRES                  := reg.CGRUPPRES;
        v_dados.CTIPOCONT                  := reg.CTIPOCONT;
        v_dados.NNUMEGLOSA                 := reg.NNUMEGLOSA;
        v_dados.CGLOSALOTE                 := reg.CGLOSALOTE;
        v_dados.NNUMECLCON                 := reg.NNUMECLCON;
        v_dados.CCREDPRES                  := reg.CCREDPRES;
        v_dados.CNATUCPRE                  := reg.CNATUCPRE;
        v_dados.GRUPO_SOLICITANTE          := reg.GRUPO_SOLICITANTE;
        v_dados.REDE_SOLICITANTE           := reg.REDE_SOLICITANTE;
        v_dados.CREDENCIAMENTO_SOLICITANTE := reg.CREDENCIAMENTO_SOLICITANTE;
        v_dados.NNUMECPPRE                 := reg.NNUMECPPRE;
        v_dados.NNUMECPRE                  := reg.NNUMECPRE;
        v_dados.CATOICPRE                  := reg.CATOICPRE;
        v_dados.CCTB_CONGE                 := reg.CCTB_CONGE;
        v_dados.CCODIPRES                  := reg.CCODIPRES;
        v_dados.NNUMECLAPR                 := reg.NNUMECLAPR;
        v_dados.NNUMETCON                  := reg.NNUMETCON;
        v_dados.NNUMEMCON                  := reg.NNUMEMCON;
        v_dados.NNUMEMMCON                 := reg.NNUMEMMCON;
        v_dados.NFACACPRE                  := reg.NFACACPRE;
        v_dados.NLOCAPRES                  := reg.NLOCAPRES;
        v_dados.CCATELOTE                  := reg.CCATELOTE;
        v_dados.NNUMEPACOT                 := reg.NNUMEPACOT;
        v_dados.CTPMNCPRE                  := reg.CTPMNCPRE;
        pipe row (v_dados);
      end loop;

      -- Reembolso de usuarios
      -- Órteses e Próteses de reembolso
      -- ctipopmed da view fica com '<'
      for reg in (select hsscont.nnumeusua,hsscont.nnumetitu nnumetitu_cont,hsscont.nnumeclcon,
                         hsscont.dcriacont,hsscont.ccortcont,hsscont.datencont,hsscont.daltacont,
                         hsscont.cambucont,hsscont.csip_cont,hsscont.cdespcont,hsscont.ctipocont,
                         hsscont.nnumecont,to_char(null) ccodipmed,0 nnumeppre,to_number(null) nnumetaxa,
                         to_number(null) nnumeglosa,to_number(null) nnumecpre,to_char(null) catoicpre,to_number(null) nnumetcon,
                         to_number(null) nnumemcon,hssmmcon.nnumemmcon,'MTS' ato,'R' cnatucpre,
                         pkg_util.arredondaABNT(nvl(hssmmcon.npquammcon,0) * nvl(hssmmcon.npvalmmcon,0),2) hospitalar,0 honorarios,
                         to_number(null) cnomepmed,'<' ctipopmed,
                         hsslote.nnumeconge,hsslote.nnumelote,hsslote.nprotlote,hsslote.nnumeestab,
                         hsslote.cglosalote,hsslote.dprevlote,hsslote.drecelote,hsslote.cprovlote,
                         hsslote.ctpaglote,hsslote.ccomplote,hsslote.dcomplote,hsslote.cdesclote,
                         hsslote.cnotalote,hsslote.cgpaglote,
                         to_number(nvl(to_char(hsslote.drecelote,'DD'),'01')) dia,
                         nvl(cctb_conge,'S') cctb_conge,
                         hsscont.nnumepres,to_number(null) nnumecppre,hsslote.dprevlote dpagappre, hsslote.drecelote demisppre,
                         finpres.ccgc_pres,finpres.nnumeclapr,finpres.ccodipres,'F' cpesspres,
                         'REEMBOLSO DE USUARIOS' cnomepres,'P' cfconpres,'1' catenpres, 'M' cgruppres,
                         finpres.ccredpres,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres,
                         solicitante.cgruppres grupo_solicitante,solicitante.credepres rede_solicitante, solicitante.ccredpres credenciamento_solicitante,
                         to_number(null) nnumepcon, to_number(null) nfacacpre,16 tipo, hsscont.nlocapres, hsslote.ccatelote,to_number(null) nnumepacot, to_char(null) ctpmncpre
                    from hsscont,hssmmcon,estprodu,hsslote,hssconge,finpres,hssconf,finpres solicitante
                   where hsscont.nnumecont = conta.nnumecont
                     and hsscont.nnumecont = hssmmcon.nnumecont
                     and hssmmcon.nnumeprodu = estprodu.nnumeprodu
                  -- Se foi lancado como OPME, devera ser considerado independente do tipo do produto
                  -- and estprodu.ctipoprodu in ('O','E')
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.cgpaglote = 'R'
                     and hsslote.nnumeconge = hssconge.nnumeconge(+)
                     and hsscont.nnumepres = finpres.nnumepres
                     and hssconf.copmeconf = '2'
                     and hsscont.nsolipres = solicitante.nnumepres(+)) loop

        v_dados.NNUMECONT                  := reg.NNUMECONT;
        v_dados.NNUMECONGE                 := reg.NNUMECONGE;
        v_dados.NNUMEUSUA                  := reg.NNUMEUSUA;
        v_dados.NNUMETITU_CONT             := reg.NNUMETITU_CONT;
        v_dados.CREDEPRES                  := reg.CREDEPRES;
        v_dados.CCGC_PRES                  := reg.CCGC_PRES;
        v_dados.DCRIACONT                  := reg.DCRIACONT;
        v_dados.CCORTCONT                  := reg.CCORTCONT;
        v_dados.DATENCONT                  := reg.DATENCONT;
        v_dados.DALTACONT                  := reg.DALTACONT;
        v_dados.DPREVLOTE                  := reg.DPREVLOTE;
        v_dados.DRECELOTE                  := reg.DRECELOTE;
        v_dados.CPROVLOTE                  := reg.CPROVLOTE;
        v_dados.HOSPITALAR                 := reg.HOSPITALAR;
        v_dados.HONORARIOS                 := reg.HONORARIOS;
        v_dados.NNUMEPRES                  := reg.NNUMEPRES;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CCOMPLOTE                  := reg.CCOMPLOTE;
        v_dados.CTIPOPMED                  := reg.CTIPOPMED;
        v_dados.DCOMPLOTE                  := reg.DCOMPLOTE;
        v_dados.CDESCLOTE                  := reg.CDESCLOTE;
        v_dados.DIA                        := reg.DIA;
        v_dados.CPESSPRES                  := reg.CPESSPRES;
        v_dados.CNOMEPRES                  := reg.CNOMEPRES;
        v_dados.NNUMELOTE                  := reg.NNUMELOTE;
        v_dados.NPROTLOTE                  := reg.NPROTLOTE;
        v_dados.CFCONPRES                  := reg.CFCONPRES;
        v_dados.CCODIPMED                  := reg.CCODIPMED;
        v_dados.CNOMEPMED                  := reg.CNOMEPMED;
        v_dados.ATO                        := reg.ATO;
        v_dados.DPAGAPPRE                  := reg.DPAGAPPRE;
        v_dados.DEMISPPRE                  := reg.DEMISPPRE;
        v_dados.NNUMEPPRE                  := reg.NNUMEPPRE;
        v_dados.CAMBUCONT                  := reg.CAMBUCONT;
        v_dados.CSIP_CONT                  := reg.CSIP_CONT;
        v_dados.CNOTALOTE                  := reg.CNOTALOTE;
        v_dados.CDESPCONT                  := reg.CDESPCONT;
        v_dados.NNUMEPCON                  := reg.NNUMEPCON;
        v_dados.NNUMETAXA                  := reg.NNUMETAXA;
        v_dados.TIPO                       := reg.TIPO;
        v_dados.CGPAGLOTE                  := reg.CGPAGLOTE;
        v_dados.NNUMEESTAB                 := reg.NNUMEESTAB;
        v_dados.CATENPRES                  := reg.CATENPRES;
        v_dados.CGRUPPRES                  := reg.CGRUPPRES;
        v_dados.CTIPOCONT                  := reg.CTIPOCONT;
        v_dados.NNUMEGLOSA                 := reg.NNUMEGLOSA;
        v_dados.CGLOSALOTE                 := reg.CGLOSALOTE;
        v_dados.NNUMECLCON                 := reg.NNUMECLCON;
        v_dados.CCREDPRES                  := reg.CCREDPRES;
        v_dados.CNATUCPRE                  := reg.CNATUCPRE;
        v_dados.GRUPO_SOLICITANTE          := reg.GRUPO_SOLICITANTE;
        v_dados.REDE_SOLICITANTE           := reg.REDE_SOLICITANTE;
        v_dados.CREDENCIAMENTO_SOLICITANTE := reg.CREDENCIAMENTO_SOLICITANTE;
        v_dados.NNUMECPPRE                 := reg.NNUMECPPRE;
        v_dados.NNUMECPRE                  := reg.NNUMECPRE;
        v_dados.CATOICPRE                  := reg.CATOICPRE;
        v_dados.CCTB_CONGE                 := reg.CCTB_CONGE;
        v_dados.CCODIPRES                  := reg.CCODIPRES;
        v_dados.NNUMECLAPR                 := reg.NNUMECLAPR;
        v_dados.NNUMETCON                  := reg.NNUMETCON;
        v_dados.NNUMEMCON                  := reg.NNUMEMCON;
        v_dados.NNUMEMMCON                 := reg.NNUMEMMCON;
        v_dados.NFACACPRE                  := reg.NFACACPRE;
        v_dados.NLOCAPRES                  := reg.NLOCAPRES;
        v_dados.CCATELOTE                  := reg.CCATELOTE;
        v_dados.NNUMEPACOT                 := reg.NNUMEPACOT;
        v_dados.CTPMNCPRE                  := reg.CTPMNCPRE;
        pipe row (v_dados);
      end loop;

      -- Reembolso de usuarios
      -- Pagamento de taxas
      -- ctipopmed da view fica com '='
      for reg in (select hsscont.nnumeusua,hsscont.nnumetitu nnumetitu_cont,hsscont.nnumeclcon,
                         hsscont.dcriacont,hsscont.ccortcont,hsscont.datencont,hsscont.daltacont,
                         hsscont.cambucont,hsscont.csip_cont,hsscont.cdespcont,hsscont.ctipocont,
                         hsscont.nnumecont,to_char(null) ccodipmed,0 nnumeppre,to_number(null) nnumetaxa,
                         to_number(null) nnumeglosa,to_number(null) nnumecpre,to_char(null) catoicpre,to_number(null) nnumetcon,
                         to_number(null) nnumemcon,to_number(null) nnumemmcon,'MTS' ato,'R' cnatucpre,
                         total_taxas(hsscont.nnumecont) hospitalar,0 honorarios,
                         to_number(null) cnomepmed,'=' ctipopmed,
                         nvl(hsslote.nnumeconge,hsstitu.nnumeconge) nnumeconge,hsslote.nnumelote,hsslote.nprotlote,hsslote.nnumeestab,
                         hsslote.cglosalote,hsslote.dprevlote,hsslote.drecelote,hsslote.cprovlote,
                         hsslote.ctpaglote,hsslote.ccomplote,hsslote.dcomplote,hsslote.cdesclote,
                         hsslote.cnotalote,hsslote.cgpaglote,
                         to_number(nvl(to_char(hsslote.drecelote,'DD'),'01')) dia,
                         nvl((select cctb_conge from hssconge where nnumeconge = nvl(hsslote.nnumeconge,hsstitu.nnumeconge)),'S') cctb_conge,
                         hsscont.nnumepres,to_number(null) nnumecppre,hsslote.dprevlote dpagappre, hsslote.drecelote demisppre,
                         finpres.ccgc_pres,finpres.nnumeclapr,finpres.ccodipres,'F' cpesspres,
                         'REEMBOLSO DE USUARIOS' cnomepres,'P' cfconpres,'1' catenpres, 'M' cgruppres,
                         finpres.ccredpres,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres,
                         solicitante.cgruppres grupo_solicitante,solicitante.credepres rede_solicitante, solicitante.ccredpres credenciamento_solicitante,
                         to_number(null) nnumepcon, to_number(null) nfacacpre,8 tipo, hsscont.nlocapres, hsslote.ccatelote,to_number(null) nnumepacot, to_char(null) ctpmncpre
                    from hsscont,hsslote,hssusua,hsstitu,finpres,finpres solicitante
                   where hsscont.nnumecont = conta.nnumecont
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.cgpaglote = 'R'
                     and hsscont.nnumeusua = hssusua.nnumeusua
                     and hssusua.nnumetitu = hsstitu.nnumetitu
                     and hsscont.nnumepres = finpres.nnumepres
                     and hsscont.nsolipres = solicitante.nnumepres(+)) loop

        v_dados.NNUMECONT                  := reg.NNUMECONT;
        v_dados.NNUMECONGE                 := reg.NNUMECONGE;
        v_dados.NNUMEUSUA                  := reg.NNUMEUSUA;
        v_dados.NNUMETITU_CONT             := reg.NNUMETITU_CONT;
        v_dados.CREDEPRES                  := reg.CREDEPRES;
        v_dados.CCGC_PRES                  := reg.CCGC_PRES;
        v_dados.DCRIACONT                  := reg.DCRIACONT;
        v_dados.CCORTCONT                  := reg.CCORTCONT;
        v_dados.DATENCONT                  := reg.DATENCONT;
        v_dados.DALTACONT                  := reg.DALTACONT;
        v_dados.DPREVLOTE                  := reg.DPREVLOTE;
        v_dados.DRECELOTE                  := reg.DRECELOTE;
        v_dados.CPROVLOTE                  := reg.CPROVLOTE;
        v_dados.HOSPITALAR                 := reg.HOSPITALAR;
        v_dados.HONORARIOS                 := reg.HONORARIOS;
        v_dados.NNUMEPRES                  := reg.NNUMEPRES;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CCOMPLOTE                  := reg.CCOMPLOTE;
        v_dados.CTIPOPMED                  := reg.CTIPOPMED;
        v_dados.DCOMPLOTE                  := reg.DCOMPLOTE;
        v_dados.CDESCLOTE                  := reg.CDESCLOTE;
        v_dados.DIA                        := reg.DIA;
        v_dados.CPESSPRES                  := reg.CPESSPRES;
        v_dados.CNOMEPRES                  := reg.CNOMEPRES;
        v_dados.NNUMELOTE                  := reg.NNUMELOTE;
        v_dados.NPROTLOTE                  := reg.NPROTLOTE;
        v_dados.CFCONPRES                  := reg.CFCONPRES;
        v_dados.CCODIPMED                  := reg.CCODIPMED;
        v_dados.CNOMEPMED                  := reg.CNOMEPMED;
        v_dados.ATO                        := reg.ATO;
        v_dados.DPAGAPPRE                  := reg.DPAGAPPRE;
        v_dados.DEMISPPRE                  := reg.DEMISPPRE;
        v_dados.NNUMEPPRE                  := reg.NNUMEPPRE;
        v_dados.CAMBUCONT                  := reg.CAMBUCONT;
        v_dados.CSIP_CONT                  := reg.CSIP_CONT;
        v_dados.CNOTALOTE                  := reg.CNOTALOTE;
        v_dados.CDESPCONT                  := reg.CDESPCONT;
        v_dados.NNUMEPCON                  := reg.NNUMEPCON;
        v_dados.NNUMETAXA                  := reg.NNUMETAXA;
        v_dados.TIPO                       := reg.TIPO;
        v_dados.CGPAGLOTE                  := reg.CGPAGLOTE;
        v_dados.NNUMEESTAB                 := reg.NNUMEESTAB;
        v_dados.CATENPRES                  := reg.CATENPRES;
        v_dados.CGRUPPRES                  := reg.CGRUPPRES;
        v_dados.CTIPOCONT                  := reg.CTIPOCONT;
        v_dados.NNUMEGLOSA                 := reg.NNUMEGLOSA;
        v_dados.CGLOSALOTE                 := reg.CGLOSALOTE;
        v_dados.NNUMECLCON                 := reg.NNUMECLCON;
        v_dados.CCREDPRES                  := reg.CCREDPRES;
        v_dados.CNATUCPRE                  := reg.CNATUCPRE;
        v_dados.GRUPO_SOLICITANTE          := reg.GRUPO_SOLICITANTE;
        v_dados.REDE_SOLICITANTE           := reg.REDE_SOLICITANTE;
        v_dados.CREDENCIAMENTO_SOLICITANTE := reg.CREDENCIAMENTO_SOLICITANTE;
        v_dados.NNUMECPPRE                 := reg.NNUMECPPRE;
        v_dados.NNUMECPRE                  := reg.NNUMECPRE;
        v_dados.CATOICPRE                  := reg.CATOICPRE;
        v_dados.CCTB_CONGE                 := reg.CCTB_CONGE;
        v_dados.CCODIPRES                  := reg.CCODIPRES;
        v_dados.NNUMECLAPR                 := reg.NNUMECLAPR;
        v_dados.NNUMETCON                  := reg.NNUMETCON;
        v_dados.NNUMEMCON                  := reg.NNUMEMCON;
        v_dados.NNUMEMMCON                 := reg.NNUMEMMCON;
        v_dados.NFACACPRE                  := reg.NFACACPRE;
        v_dados.NLOCAPRES                  := reg.NLOCAPRES;
        v_dados.CCATELOTE                  := reg.CCATELOTE;
        v_dados.NNUMEPACOT                 := reg.NNUMEPACOT;
        v_dados.CTPMNCPRE                  := reg.CTPMNCPRE;
        pipe row (v_dados);
      end loop;

      -- Reembolso de usuarios
      -- Pagamento de taxas de sala
      -- ctipopmed da view fica com '='
      for reg in (select hsscont.nnumeusua,hsscont.nnumetitu nnumetitu_cont,hsscont.nnumeclcon,
                         hsscont.dcriacont,hsscont.ccortcont,hsscont.datencont,hsscont.daltacont,
                         hsscont.cambucont,hsscont.csip_cont,hsscont.cdespcont,hsscont.ctipocont,
                         hsscont.nnumecont,hsspcon.ccodipmed,0 nnumeppre,to_number(null) nnumetaxa,
                         to_number(null) nnumeglosa,to_number(null) nnumecpre,to_char(null) catoicpre,to_number(null) nnumetcon,
                         to_number(null) nnumemcon,to_number(null) nnumemmcon,'S' ato,'R' cnatucpre,
                         nvl(hsspcon.nsalapcon,0) hospitalar,0 honorarios,
                         hsspmed.cnomepmed,hsspmed.ctipopmed,
                         nvl(hsslote.nnumeconge,hsstitu.nnumeconge) nnumeconge,hsslote.nnumelote,hsslote.nprotlote,hsslote.nnumeestab,
                         hsslote.cglosalote,hsslote.dprevlote,hsslote.drecelote,hsslote.cprovlote,
                         hsslote.ctpaglote,hsslote.ccomplote,hsslote.dcomplote,hsslote.cdesclote,
                         hsslote.cnotalote,hsslote.cgpaglote,
                         to_number(nvl(to_char(hsslote.drecelote,'DD'),'01')) dia,
                         nvl((select cctb_conge from hssconge where nnumeconge = nvl(hsslote.nnumeconge,hsstitu.nnumeconge)),'S') cctb_conge,
                         hsscont.nnumepres,to_number(null) nnumecppre,hsslote.dprevlote dpagappre, hsslote.drecelote demisppre,
                         finpres.ccgc_pres,finpres.nnumeclapr,finpres.ccodipres,'F' cpesspres,
                         'REEMBOLSO DE USUARIOS' cnomepres,'P' cfconpres,'1' catenpres, 'M' cgruppres,
                         finpres.ccredpres,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres,
                         solicitante.cgruppres grupo_solicitante,solicitante.credepres rede_solicitante, solicitante.ccredpres credenciamento_solicitante,
                         hsspcon.nnumepcon, to_number(null) nfacacpre,9 tipo, hsscont.nlocapres, hsslote.ccatelote,to_number(null) nnumepacot, to_char(null) ctpmncpre
                    from hsscont,hsspcon,hsspmed,hsslote,hssusua,hsstitu,finpres,finpres solicitante
                   where hsscont.nnumecont = conta.nnumecont
                     and hsscont.nnumecont = hsspcon.nnumecont
                     and hsspcon.ccodipmed = hsspmed.ccodipmed
                     and hsspcon.nsalapcon > 0
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.cgpaglote = 'R'
                     and hsscont.nnumeusua = hssusua.nnumeusua
                     and hssusua.nnumetitu = hsstitu.nnumetitu
                     and hsscont.nnumepres = finpres.nnumepres
                     and hsscont.nsolipres = solicitante.nnumepres(+)) loop

        v_dados.NNUMECONT                  := reg.NNUMECONT;
        v_dados.NNUMECONGE                 := reg.NNUMECONGE;
        v_dados.NNUMEUSUA                  := reg.NNUMEUSUA;
        v_dados.NNUMETITU_CONT             := reg.NNUMETITU_CONT;
        v_dados.CREDEPRES                  := reg.CREDEPRES;
        v_dados.CCGC_PRES                  := reg.CCGC_PRES;
        v_dados.DCRIACONT                  := reg.DCRIACONT;
        v_dados.CCORTCONT                  := reg.CCORTCONT;
        v_dados.DATENCONT                  := reg.DATENCONT;
        v_dados.DALTACONT                  := reg.DALTACONT;
        v_dados.DPREVLOTE                  := reg.DPREVLOTE;
        v_dados.DRECELOTE                  := reg.DRECELOTE;
        v_dados.CPROVLOTE                  := reg.CPROVLOTE;
        v_dados.HOSPITALAR                 := reg.HOSPITALAR;
        v_dados.HONORARIOS                 := reg.HONORARIOS;
        v_dados.NNUMEPRES                  := reg.NNUMEPRES;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CCOMPLOTE                  := reg.CCOMPLOTE;
        v_dados.CTIPOPMED                  := reg.CTIPOPMED;
        v_dados.DCOMPLOTE                  := reg.DCOMPLOTE;
        v_dados.CDESCLOTE                  := reg.CDESCLOTE;
        v_dados.DIA                        := reg.DIA;
        v_dados.CPESSPRES                  := reg.CPESSPRES;
        v_dados.CNOMEPRES                  := reg.CNOMEPRES;
        v_dados.NNUMELOTE                  := reg.NNUMELOTE;
        v_dados.NPROTLOTE                  := reg.NPROTLOTE;
        v_dados.CFCONPRES                  := reg.CFCONPRES;
        v_dados.CCODIPMED                  := reg.CCODIPMED;
        v_dados.CNOMEPMED                  := reg.CNOMEPMED;
        v_dados.ATO                        := reg.ATO;
        v_dados.DPAGAPPRE                  := reg.DPAGAPPRE;
        v_dados.DEMISPPRE                  := reg.DEMISPPRE;
        v_dados.NNUMEPPRE                  := reg.NNUMEPPRE;
        v_dados.CAMBUCONT                  := reg.CAMBUCONT;
        v_dados.CSIP_CONT                  := reg.CSIP_CONT;
        v_dados.CNOTALOTE                  := reg.CNOTALOTE;
        v_dados.CDESPCONT                  := reg.CDESPCONT;
        v_dados.NNUMEPCON                  := reg.NNUMEPCON;
        v_dados.NNUMETAXA                  := reg.NNUMETAXA;
        v_dados.TIPO                       := reg.TIPO;
        v_dados.CGPAGLOTE                  := reg.CGPAGLOTE;
        v_dados.NNUMEESTAB                 := reg.NNUMEESTAB;
        v_dados.CATENPRES                  := reg.CATENPRES;
        v_dados.CGRUPPRES                  := reg.CGRUPPRES;
        v_dados.CTIPOCONT                  := reg.CTIPOCONT;
        v_dados.NNUMEGLOSA                 := reg.NNUMEGLOSA;
        v_dados.CGLOSALOTE                 := reg.CGLOSALOTE;
        v_dados.NNUMECLCON                 := reg.NNUMECLCON;
        v_dados.CCREDPRES                  := reg.CCREDPRES;
        v_dados.CNATUCPRE                  := reg.CNATUCPRE;
        v_dados.GRUPO_SOLICITANTE          := reg.GRUPO_SOLICITANTE;
        v_dados.REDE_SOLICITANTE           := reg.REDE_SOLICITANTE;
        v_dados.CREDENCIAMENTO_SOLICITANTE := reg.CREDENCIAMENTO_SOLICITANTE;
        v_dados.NNUMECPPRE                 := reg.NNUMECPPRE;
        v_dados.NNUMECPRE                  := reg.NNUMECPRE;
        v_dados.CATOICPRE                  := reg.CATOICPRE;
        v_dados.CCTB_CONGE                 := reg.CCTB_CONGE;
        v_dados.CCODIPRES                  := reg.CCODIPRES;
        v_dados.NNUMECLAPR                 := reg.NNUMECLAPR;
        v_dados.NNUMETCON                  := reg.NNUMETCON;
        v_dados.NNUMEMCON                  := reg.NNUMEMCON;
        v_dados.NNUMEMMCON                 := reg.NNUMEMMCON;
        v_dados.NFACACPRE                  := reg.NFACACPRE;
        v_dados.NLOCAPRES                  := reg.NLOCAPRES;
        v_dados.CCATELOTE                  := reg.CCATELOTE;
        v_dados.NNUMEPACOT                 := reg.NNUMEPACOT;
        v_dados.CTPMNCPRE                  := reg.CTPMNCPRE;
        pipe row (v_dados);
      end loop;
    end loop;

    --Registros que são contas pre-faturadas, caso não tenha não efetuar o SQL.
    for conta in (select hsscont.nnumecont
                    from hsscont, hsslote
                   where p_Quadro is null
                     and p_IdConta is not null
                     and hsscont.nnumecont = p_IdConta
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.cgpaglote in ('C','G')
                  union all
                  select hsscont.nnumecont
                    from hsscont, hsslote
                   where p_Quadro = '0'
                     and ((hsscont.nnumecont = p_IdConta) or (p_IdConta is null))
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.cgpaglote in ('C','G')
                     and hsslote.dcomplote >= p_DataInicio
                     and hsslote.dcomplote < p_DataFim +1) loop

      -- Contas pre-faturadas
      -- pagamento de honorarios medicos
      -- observar join com hsspmed
      -- ctipopmed da view vem diretamente da ctipopmed da hsspmed
      for reg in (select hsscont.nnumeusua,hsscont.nnumetitu nnumetitu_cont,hsscont.nnumeclcon,
                         hsscont.dcriacont,hsscont.ccortcont,hsscont.datencont,hsscont.daltacont,
                         hsscont.cambucont,hsscont.csip_cont,hsscont.cdespcont,hsscont.ctipocont,
                         hsscont.nnumecont,hsspcon.ccodipmed ccodipmed,0 nnumeppre,to_number(null) nnumetaxa,
                         to_number(null) nnumeglosa,to_number(null) nnumecpre,to_char(null) catoicpre,to_number(null) nnumetcon,
                         to_number(null) nnumemcon,to_number(null) nnumemmcon,'P' ato,'P' cnatucpre,
                         0 hospitalar,round( nvl(nciruhono,0) + nvl(naneshono,0) + nvl(nauxahono,0) + nvl(nprimhono,0) +
                                             nvl(nseguhono,0) + nvl(nterchono,0) + nvl(nquarhono,0) +
                                             nvl(ninsthono,0) + nvl(ncuoppcon,0) + nvl(nvfilpcon,0)  ,2) honorarios,
                         hsspmed.cnomepmed,hsspmed.ctipopmed,
                         hsslote.nnumeconge,hsslote.nnumelote,hsslote.nprotlote,hsslote.nnumeestab,
                         hsslote.cglosalote,hsslote.dprevlote,hsslote.drecelote,hsslote.cprovlote,
                         hsslote.ctpaglote,hsslote.ccomplote,hsslote.dcomplote,hsslote.cdesclote,
                         hsslote.cnotalote,hsslote.cgpaglote,
                         to_number(nvl(to_char(hsslote.drecelote,'DD'),'01')) dia,
                         nvl(cctb_conge,'S') cctb_conge,
                         hsspcon.nnumepres,to_number(null) nnumecppre,hsslote.dprevlote dpagappre,hsslote.drecelote demisppre,
                         finpres.ccgc_pres,finpres.nnumeclapr,finpres.ccodipres,finpres.cpesspres,
                         finpres.cnomepres,finpres.cfconpres,finpres.catenpres, finpres.cgruppres,
                         finpres.ccredpres,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres,
                         solicitante.cgruppres grupo_solicitante,solicitante.credepres rede_solicitante, solicitante.ccredpres credenciamento_solicitante,
                         hsspcon.nnumepcon, to_number(null) nfacacpre,10 tipo, hsscont.nlocapres, hsslote.ccatelote,to_number(null) nnumepacot, to_char(null) ctpmncpre
                    from hsscont,hsspcon,hsspmed,hsslote,hssconge,finpres,finpres solicitante
                   where hsscont.nnumecont = conta.nnumecont
                     and hsscont.nnumecont = hsspcon.nnumecont
                     and hsspcon.ccodipmed = hsspmed.ccodipmed
                     and hsspcon.nnumepres = finpres.nnumepres
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.cgpaglote in ('C','G')
                     and hsslote.nnumeconge = hssconge.nnumeconge(+)
                     and hsscont.nsolipres = solicitante.nnumepres(+)) loop

        v_dados.NNUMECONT                  := reg.NNUMECONT;
        v_dados.NNUMECONGE                 := reg.NNUMECONGE;
        v_dados.NNUMEUSUA                  := reg.NNUMEUSUA;
        v_dados.NNUMETITU_CONT             := reg.NNUMETITU_CONT;
        v_dados.CREDEPRES                  := reg.CREDEPRES;
        v_dados.CCGC_PRES                  := reg.CCGC_PRES;
        v_dados.DCRIACONT                  := reg.DCRIACONT;
        v_dados.CCORTCONT                  := reg.CCORTCONT;
        v_dados.DATENCONT                  := reg.DATENCONT;
        v_dados.DALTACONT                  := reg.DALTACONT;
        v_dados.DPREVLOTE                  := reg.DPREVLOTE;
        v_dados.DRECELOTE                  := reg.DRECELOTE;
        v_dados.CPROVLOTE                  := reg.CPROVLOTE;
        v_dados.HOSPITALAR                 := reg.HOSPITALAR;
        v_dados.HONORARIOS                 := reg.HONORARIOS;
        v_dados.NNUMEPRES                  := reg.NNUMEPRES;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CCOMPLOTE                  := reg.CCOMPLOTE;
        v_dados.CTIPOPMED                  := reg.CTIPOPMED;
        v_dados.DCOMPLOTE                  := reg.DCOMPLOTE;
        v_dados.CDESCLOTE                  := reg.CDESCLOTE;
        v_dados.DIA                        := reg.DIA;
        v_dados.CPESSPRES                  := reg.CPESSPRES;
        v_dados.CNOMEPRES                  := reg.CNOMEPRES;
        v_dados.NNUMELOTE                  := reg.NNUMELOTE;
        v_dados.NPROTLOTE                  := reg.NPROTLOTE;
        v_dados.CFCONPRES                  := reg.CFCONPRES;
        v_dados.CCODIPMED                  := reg.CCODIPMED;
        v_dados.CNOMEPMED                  := reg.CNOMEPMED;
        v_dados.ATO                        := reg.ATO;
        v_dados.DPAGAPPRE                  := reg.DPAGAPPRE;
        v_dados.DEMISPPRE                  := reg.DEMISPPRE;
        v_dados.NNUMEPPRE                  := reg.NNUMEPPRE;
        v_dados.CAMBUCONT                  := reg.CAMBUCONT;
        v_dados.CSIP_CONT                  := reg.CSIP_CONT;
        v_dados.CNOTALOTE                  := reg.CNOTALOTE;
        v_dados.CDESPCONT                  := reg.CDESPCONT;
        v_dados.NNUMEPCON                  := reg.NNUMEPCON;
        v_dados.NNUMETAXA                  := reg.NNUMETAXA;
        v_dados.TIPO                       := reg.TIPO;
        v_dados.CGPAGLOTE                  := reg.CGPAGLOTE;
        v_dados.NNUMEESTAB                 := reg.NNUMEESTAB;
        v_dados.CATENPRES                  := reg.CATENPRES;
        v_dados.CGRUPPRES                  := reg.CGRUPPRES;
        v_dados.CTIPOCONT                  := reg.CTIPOCONT;
        v_dados.NNUMEGLOSA                 := reg.NNUMEGLOSA;
        v_dados.CGLOSALOTE                 := reg.CGLOSALOTE;
        v_dados.NNUMECLCON                 := reg.NNUMECLCON;
        v_dados.CCREDPRES                  := reg.CCREDPRES;
        v_dados.CNATUCPRE                  := reg.CNATUCPRE;
        v_dados.GRUPO_SOLICITANTE          := reg.GRUPO_SOLICITANTE;
        v_dados.REDE_SOLICITANTE           := reg.REDE_SOLICITANTE;
        v_dados.CREDENCIAMENTO_SOLICITANTE := reg.CREDENCIAMENTO_SOLICITANTE;
        v_dados.NNUMECPPRE                 := reg.NNUMECPPRE;
        v_dados.NNUMECPRE                  := reg.NNUMECPRE;
        v_dados.CATOICPRE                  := reg.CATOICPRE;
        v_dados.CCTB_CONGE                 := reg.CCTB_CONGE;
        v_dados.CCODIPRES                  := reg.CCODIPRES;
        v_dados.NNUMECLAPR                 := reg.NNUMECLAPR;
        v_dados.NNUMETCON                  := reg.NNUMETCON;
        v_dados.NNUMEMCON                  := reg.NNUMEMCON;
        v_dados.NNUMEMMCON                 := reg.NNUMEMMCON;
        v_dados.NFACACPRE                  := reg.NFACACPRE;
        v_dados.NLOCAPRES                  := reg.NLOCAPRES;
        v_dados.CCATELOTE                  := reg.CCATELOTE;
        v_dados.NNUMEPACOT                 := reg.NNUMEPACOT;
        v_dados.CTPMNCPRE                  := reg.CTPMNCPRE;
        pipe row (v_dados);
      end loop;

      -- Contas pre-faturadas
      -- Pagamento de taxas
      -- ctipopmed da view fica com '='
      for reg in (select hsscont.nnumeusua,hsscont.nnumetitu nnumetitu_cont,hsscont.nnumeclcon,
                         hsscont.dcriacont,hsscont.ccortcont,hsscont.datencont,hsscont.daltacont,
                         hsscont.cambucont,hsscont.csip_cont,hsscont.cdespcont,hsscont.ctipocont,
                         hsscont.nnumecont,to_char(null) ccodipmed,0 nnumeppre,to_number(null) nnumetaxa,
                         to_number(null) nnumeglosa,to_number(null) nnumecpre,to_char(null) catoicpre,hsstcon.nnumetcon,
                         to_number(null) nnumemcon,to_number(null) nnumemmcon,'MTS' ato,'T' cnatucpre,
                         hsstcon.nquantcon * hsstcon.nvalotcon hospitalar,0 honorarios,
                         to_char(null) cnomepmed,'=' ctipopmed,
                         hsslote.nnumeconge,hsslote.nnumelote,hsslote.nprotlote,hsslote.nnumeestab,
                         hsslote.cglosalote,hsslote.dprevlote,hsslote.drecelote,hsslote.cprovlote,
                         hsslote.ctpaglote,hsslote.ccomplote,hsslote.dcomplote,hsslote.cdesclote,
                         hsslote.cnotalote,hsslote.cgpaglote,
                         to_number(nvl(to_char(hsslote.drecelote,'DD'),'01')) dia,
                         nvl(cctb_conge,'S') cctb_conge,
                         finpres.nnumepres,to_number(null) nnumecppre,hsslote.dprevlote dpagappre,hsslote.drecelote demisppre,
                         finpres.ccgc_pres,finpres.nnumeclapr,finpres.ccodipres,finpres.cpesspres,
                         finpres.cnomepres,finpres.cfconpres,finpres.catenpres, finpres.cgruppres,
                         finpres.ccredpres,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres,
                         solicitante.cgruppres grupo_solicitante,solicitante.credepres rede_solicitante, solicitante.ccredpres credenciamento_solicitante,
                         to_number(null) nnumepcon, to_number(null) nfacacpre,11 tipo, hsscont.nlocapres, hsslote.ccatelote,to_number(null) nnumepacot, to_char(null) ctpmncpre
                    from hsscont,hsstcon,hsslote,hssconge,finpres,finpres solicitante
                   where hsscont.nnumecont = conta.nnumecont
                     and hsscont.nnumecont = hsstcon.nnumecont
                     and nvl(hsstcon.ntaxapres,hsscont.nnumepres) = finpres.nnumepres
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.cgpaglote in ('C','G')
                     and hsslote.nnumeconge = hssconge.nnumeconge(+)
                     and hsscont.nsolipres = solicitante.nnumepres(+)) loop

        v_dados.NNUMECONT                  := reg.NNUMECONT;
        v_dados.NNUMECONGE                 := reg.NNUMECONGE;
        v_dados.NNUMEUSUA                  := reg.NNUMEUSUA;
        v_dados.NNUMETITU_CONT             := reg.NNUMETITU_CONT;
        v_dados.CREDEPRES                  := reg.CREDEPRES;
        v_dados.CCGC_PRES                  := reg.CCGC_PRES;
        v_dados.DCRIACONT                  := reg.DCRIACONT;
        v_dados.CCORTCONT                  := reg.CCORTCONT;
        v_dados.DATENCONT                  := reg.DATENCONT;
        v_dados.DALTACONT                  := reg.DALTACONT;
        v_dados.DPREVLOTE                  := reg.DPREVLOTE;
        v_dados.DRECELOTE                  := reg.DRECELOTE;
        v_dados.CPROVLOTE                  := reg.CPROVLOTE;
        v_dados.HOSPITALAR                 := reg.HOSPITALAR;
        v_dados.HONORARIOS                 := reg.HONORARIOS;
        v_dados.NNUMEPRES                  := reg.NNUMEPRES;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CCOMPLOTE                  := reg.CCOMPLOTE;
        v_dados.CTIPOPMED                  := reg.CTIPOPMED;
        v_dados.DCOMPLOTE                  := reg.DCOMPLOTE;
        v_dados.CDESCLOTE                  := reg.CDESCLOTE;
        v_dados.DIA                        := reg.DIA;
        v_dados.CPESSPRES                  := reg.CPESSPRES;
        v_dados.CNOMEPRES                  := reg.CNOMEPRES;
        v_dados.NNUMELOTE                  := reg.NNUMELOTE;
        v_dados.NPROTLOTE                  := reg.NPROTLOTE;
        v_dados.CFCONPRES                  := reg.CFCONPRES;
        v_dados.CCODIPMED                  := reg.CCODIPMED;
        v_dados.CNOMEPMED                  := reg.CNOMEPMED;
        v_dados.ATO                        := reg.ATO;
        v_dados.DPAGAPPRE                  := reg.DPAGAPPRE;
        v_dados.DEMISPPRE                  := reg.DEMISPPRE;
        v_dados.NNUMEPPRE                  := reg.NNUMEPPRE;
        v_dados.CAMBUCONT                  := reg.CAMBUCONT;
        v_dados.CSIP_CONT                  := reg.CSIP_CONT;
        v_dados.CNOTALOTE                  := reg.CNOTALOTE;
        v_dados.CDESPCONT                  := reg.CDESPCONT;
        v_dados.NNUMEPCON                  := reg.NNUMEPCON;
        v_dados.NNUMETAXA                  := reg.NNUMETAXA;
        v_dados.TIPO                       := reg.TIPO;
        v_dados.CGPAGLOTE                  := reg.CGPAGLOTE;
        v_dados.NNUMEESTAB                 := reg.NNUMEESTAB;
        v_dados.CATENPRES                  := reg.CATENPRES;
        v_dados.CGRUPPRES                  := reg.CGRUPPRES;
        v_dados.CTIPOCONT                  := reg.CTIPOCONT;
        v_dados.NNUMEGLOSA                 := reg.NNUMEGLOSA;
        v_dados.CGLOSALOTE                 := reg.CGLOSALOTE;
        v_dados.NNUMECLCON                 := reg.NNUMECLCON;
        v_dados.CCREDPRES                  := reg.CCREDPRES;
        v_dados.CNATUCPRE                  := reg.CNATUCPRE;
        v_dados.GRUPO_SOLICITANTE          := reg.GRUPO_SOLICITANTE;
        v_dados.REDE_SOLICITANTE           := reg.REDE_SOLICITANTE;
        v_dados.CREDENCIAMENTO_SOLICITANTE := reg.CREDENCIAMENTO_SOLICITANTE;
        v_dados.NNUMECPPRE                 := reg.NNUMECPPRE;
        v_dados.NNUMECPRE                  := reg.NNUMECPRE;
        v_dados.CATOICPRE                  := reg.CATOICPRE;
        v_dados.CCTB_CONGE                 := reg.CCTB_CONGE;
        v_dados.CCODIPRES                  := reg.CCODIPRES;
        v_dados.NNUMECLAPR                 := reg.NNUMECLAPR;
        v_dados.NNUMETCON                  := reg.NNUMETCON;
        v_dados.NNUMEMCON                  := reg.NNUMEMCON;
        v_dados.NNUMEMMCON                 := reg.NNUMEMMCON;
        v_dados.NFACACPRE                  := reg.NFACACPRE;
        v_dados.NLOCAPRES                  := reg.NLOCAPRES;
        v_dados.CCATELOTE                  := reg.CCATELOTE;
        v_dados.NNUMEPACOT                 := reg.NNUMEPACOT;
        v_dados.CTPMNCPRE                  := reg.CTPMNCPRE;
        pipe row (v_dados);
      end loop;

      -- Contas pre-faturadas
      -- Pagamento de taxas de sala
      -- ctipopmed da view fica com '='
      for reg in (select hsscont.nnumeusua,hsscont.nnumetitu nnumetitu_cont,hsscont.nnumeclcon,
                         hsscont.dcriacont,hsscont.ccortcont,hsscont.datencont,hsscont.daltacont,
                         hsscont.cambucont,hsscont.csip_cont,hsscont.cdespcont,hsscont.ctipocont,
                         hsscont.nnumecont,to_char(null) ccodipmed,0 nnumeppre,to_number(null) nnumetaxa,
                         to_number(null) nnumeglosa,to_number(null) nnumecpre,to_char(null) catoicpre,to_number(null) nnumetcon,
                         to_number(null) nnumemcon,to_number(null) nnumemmcon,'S' ato,'T' cnatucpre,
                         hsspcon.nsalapcon hospitalar,0 honorarios,
                         to_char(null) cnomepmed,'=' ctipopmed,
                         hsslote.nnumeconge,hsslote.nnumelote,hsslote.nprotlote,hsslote.nnumeestab,
                         hsslote.cglosalote,hsslote.dprevlote,hsslote.drecelote,hsslote.cprovlote,
                         hsslote.ctpaglote,hsslote.ccomplote,hsslote.dcomplote,hsslote.cdesclote,
                         hsslote.cnotalote,hsslote.cgpaglote,
                         to_number(nvl(to_char(hsslote.drecelote,'DD'),'01')) dia,
                         nvl(cctb_conge,'S') cctb_conge,
                         hsscont.nnumepres,to_number(null) nnumecppre,hsslote.dprevlote dpagappre,hsslote.drecelote demisppre,
                         finpres.ccgc_pres,finpres.nnumeclapr,finpres.ccodipres,finpres.cpesspres,
                         finpres.cnomepres,finpres.cfconpres,finpres.catenpres, finpres.cgruppres,
                         finpres.ccredpres,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres,
                         solicitante.cgruppres grupo_solicitante,solicitante.credepres rede_solicitante, solicitante.ccredpres credenciamento_solicitante,
                         hsspcon.nnumepcon, to_number(null) nfacacpre,11 tipo, hsscont.nlocapres, hsslote.ccatelote,to_number(null) nnumepacot,to_char(null) ctpmncpre
                    from hsscont,hsspcon,hsspmed,hsslote,finpres,hssusua,hsstitu,finpres solicitante, hssconge
                   where hsscont.nnumecont = conta.nnumecont
                     and hsscont.nnumecont = hsspcon.nnumecont
                     and hsspcon.nsalapcon > 0
                     and hsspcon.ccodipmed = hsspmed.ccodipmed
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.cgpaglote in('C','G')
                     and hsslote.nnumeconge = hssconge.nnumeconge(+)
                     and hsscont.nnumepres = finpres.nnumepres
                     and hsscont.nnumeusua = hssusua.nnumeusua
                     and hssusua.nnumetitu = hsstitu.nnumetitu
                     and hsscont.nsolipres = solicitante.nnumepres(+)) loop

        v_dados.NNUMECONT                  := reg.NNUMECONT;
        v_dados.NNUMECONGE                 := reg.NNUMECONGE;
        v_dados.NNUMEUSUA                  := reg.NNUMEUSUA;
        v_dados.NNUMETITU_CONT             := reg.NNUMETITU_CONT;
        v_dados.CREDEPRES                  := reg.CREDEPRES;
        v_dados.CCGC_PRES                  := reg.CCGC_PRES;
        v_dados.DCRIACONT                  := reg.DCRIACONT;
        v_dados.CCORTCONT                  := reg.CCORTCONT;
        v_dados.DATENCONT                  := reg.DATENCONT;
        v_dados.DALTACONT                  := reg.DALTACONT;
        v_dados.DPREVLOTE                  := reg.DPREVLOTE;
        v_dados.DRECELOTE                  := reg.DRECELOTE;
        v_dados.CPROVLOTE                  := reg.CPROVLOTE;
        v_dados.HOSPITALAR                 := reg.HOSPITALAR;
        v_dados.HONORARIOS                 := reg.HONORARIOS;
        v_dados.NNUMEPRES                  := reg.NNUMEPRES;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CCOMPLOTE                  := reg.CCOMPLOTE;
        v_dados.CTIPOPMED                  := reg.CTIPOPMED;
        v_dados.DCOMPLOTE                  := reg.DCOMPLOTE;
        v_dados.CDESCLOTE                  := reg.CDESCLOTE;
        v_dados.DIA                        := reg.DIA;
        v_dados.CPESSPRES                  := reg.CPESSPRES;
        v_dados.CNOMEPRES                  := reg.CNOMEPRES;
        v_dados.NNUMELOTE                  := reg.NNUMELOTE;
        v_dados.NPROTLOTE                  := reg.NPROTLOTE;
        v_dados.CFCONPRES                  := reg.CFCONPRES;
        v_dados.CCODIPMED                  := reg.CCODIPMED;
        v_dados.CNOMEPMED                  := reg.CNOMEPMED;
        v_dados.ATO                        := reg.ATO;
        v_dados.DPAGAPPRE                  := reg.DPAGAPPRE;
        v_dados.DEMISPPRE                  := reg.DEMISPPRE;
        v_dados.NNUMEPPRE                  := reg.NNUMEPPRE;
        v_dados.CAMBUCONT                  := reg.CAMBUCONT;
        v_dados.CSIP_CONT                  := reg.CSIP_CONT;
        v_dados.CNOTALOTE                  := reg.CNOTALOTE;
        v_dados.CDESPCONT                  := reg.CDESPCONT;
        v_dados.NNUMEPCON                  := reg.NNUMEPCON;
        v_dados.NNUMETAXA                  := reg.NNUMETAXA;
        v_dados.TIPO                       := reg.TIPO;
        v_dados.CGPAGLOTE                  := reg.CGPAGLOTE;
        v_dados.NNUMEESTAB                 := reg.NNUMEESTAB;
        v_dados.CATENPRES                  := reg.CATENPRES;
        v_dados.CGRUPPRES                  := reg.CGRUPPRES;
        v_dados.CTIPOCONT                  := reg.CTIPOCONT;
        v_dados.NNUMEGLOSA                 := reg.NNUMEGLOSA;
        v_dados.CGLOSALOTE                 := reg.CGLOSALOTE;
        v_dados.NNUMECLCON                 := reg.NNUMECLCON;
        v_dados.CCREDPRES                  := reg.CCREDPRES;
        v_dados.CNATUCPRE                  := reg.CNATUCPRE;
        v_dados.GRUPO_SOLICITANTE          := reg.GRUPO_SOLICITANTE;
        v_dados.REDE_SOLICITANTE           := reg.REDE_SOLICITANTE;
        v_dados.CREDENCIAMENTO_SOLICITANTE := reg.CREDENCIAMENTO_SOLICITANTE;
        v_dados.NNUMECPPRE                 := reg.NNUMECPPRE;
        v_dados.NNUMECPRE                  := reg.NNUMECPRE;
        v_dados.CATOICPRE                  := reg.CATOICPRE;
        v_dados.CCTB_CONGE                 := reg.CCTB_CONGE;
        v_dados.CCODIPRES                  := reg.CCODIPRES;
        v_dados.NNUMECLAPR                 := reg.NNUMECLAPR;
        v_dados.NNUMETCON                  := reg.NNUMETCON;
        v_dados.NNUMEMCON                  := reg.NNUMEMCON;
        v_dados.NNUMEMMCON                 := reg.NNUMEMMCON;
        v_dados.NFACACPRE                  := reg.NFACACPRE;
        v_dados.NLOCAPRES                  := reg.NLOCAPRES;
        v_dados.CCATELOTE                  := reg.CCATELOTE;
        v_dados.NNUMEPACOT                 := reg.NNUMEPACOT;
        v_dados.CTPMNCPRE                  := reg.CTPMNCPRE;
        pipe row (v_dados);
      end loop;

      -- Contas pre-faturadas
      -- Pagamento de materiais
      -- ctipopmed da view fica com '<'
      for reg in (select hsscont.nnumeusua,hsscont.nnumetitu nnumetitu_cont,hsscont.nnumeclcon,
                         hsscont.dcriacont,hsscont.ccortcont,hsscont.datencont,hsscont.daltacont,
                         hsscont.cambucont,hsscont.csip_cont,hsscont.cdespcont,hsscont.ctipocont,
                         hsscont.nnumecont,to_char(null) ccodipmed,0 nnumeppre,to_number(null) nnumetaxa,
                         to_number(null) nnumeglosa,to_number(null) nnumecpre,to_char(null) catoicpre,to_number(null) nnumetcon,
                         hssmcon.nnumemcon,to_number(null) nnumemmcon,'MTS' ato,'M' cnatucpre,
                         pkg_util.arredondaABNT(hssmcon.npquamcon*hssmcon.npvalmcon,2) hospitalar,0 honorarios,
                         to_char(null) cnomepmed,'<' ctipopmed,
                         hsslote.nnumeconge,hsslote.nnumelote,hsslote.nprotlote,hsslote.nnumeestab,
                         hsslote.cglosalote,hsslote.dprevlote,hsslote.drecelote,hsslote.cprovlote,
                         hsslote.ctpaglote,hsslote.ccomplote,hsslote.dcomplote,hsslote.cdesclote,
                         hsslote.cnotalote,hsslote.cgpaglote,
                         to_number(nvl(to_char(hsslote.drecelote,'DD'),'01')) dia,
                         nvl(cctb_conge,'S') cctb_conge,
                         finpres.nnumepres,to_number(null) nnumecppre,hsslote.dprevlote dpagappre,hsslote.drecelote demisppre,
                         finpres.ccgc_pres,finpres.nnumeclapr,finpres.ccodipres,finpres.cpesspres,
                         finpres.cnomepres,finpres.cfconpres,finpres.catenpres, finpres.cgruppres,
                         finpres.ccredpres,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres,
                         solicitante.cgruppres grupo_solicitante,solicitante.credepres rede_solicitante, solicitante.ccredpres credenciamento_solicitante,
                         to_number(null) nnumepcon, to_number(null) nfacacpre,12 tipo, hsscont.nlocapres, hsslote.ccatelote,to_number(null) nnumepacot, to_char(null) ctpmncpre
                    from hsscont,hssmcon,estprodu,hsslote,finpres,finpres solicitante, hssconge
                   where hsscont.nnumecont = conta.nnumecont
                     and hsscont.nnumecont = hssmcon.nnumecont
                     and hssmcon.nnumeprodu = estprodu.nnumeprodu
                  -- Se foi lancado como OPME, devera ser considerado independente do tipo do produto
                  -- and decode(ctipoprodu,'O','O','E','O','M','M','T','T','D','T') = 'T'
                     and nvl(hssmcon.nmmatpres,hsscont.nnumepres) = finpres.nnumepres
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.cgpaglote in ('C','G')
                     and hsslote.nnumeconge = hssconge.nnumeconge(+)
                     and hsscont.nsolipres = solicitante.nnumepres(+)) loop

        v_dados.NNUMECONT                  := reg.NNUMECONT;
        v_dados.NNUMECONGE                 := reg.NNUMECONGE;
        v_dados.NNUMEUSUA                  := reg.NNUMEUSUA;
        v_dados.NNUMETITU_CONT             := reg.NNUMETITU_CONT;
        v_dados.CREDEPRES                  := reg.CREDEPRES;
        v_dados.CCGC_PRES                  := reg.CCGC_PRES;
        v_dados.DCRIACONT                  := reg.DCRIACONT;
        v_dados.CCORTCONT                  := reg.CCORTCONT;
        v_dados.DATENCONT                  := reg.DATENCONT;
        v_dados.DALTACONT                  := reg.DALTACONT;
        v_dados.DPREVLOTE                  := reg.DPREVLOTE;
        v_dados.DRECELOTE                  := reg.DRECELOTE;
        v_dados.CPROVLOTE                  := reg.CPROVLOTE;
        v_dados.HOSPITALAR                 := reg.HOSPITALAR;
        v_dados.HONORARIOS                 := reg.HONORARIOS;
        v_dados.NNUMEPRES                  := reg.NNUMEPRES;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CCOMPLOTE                  := reg.CCOMPLOTE;
        v_dados.CTIPOPMED                  := reg.CTIPOPMED;
        v_dados.DCOMPLOTE                  := reg.DCOMPLOTE;
        v_dados.CDESCLOTE                  := reg.CDESCLOTE;
        v_dados.DIA                        := reg.DIA;
        v_dados.CPESSPRES                  := reg.CPESSPRES;
        v_dados.CNOMEPRES                  := reg.CNOMEPRES;
        v_dados.NNUMELOTE                  := reg.NNUMELOTE;
        v_dados.NPROTLOTE                  := reg.NPROTLOTE;
        v_dados.CFCONPRES                  := reg.CFCONPRES;
        v_dados.CCODIPMED                  := reg.CCODIPMED;
        v_dados.CNOMEPMED                  := reg.CNOMEPMED;
        v_dados.ATO                        := reg.ATO;
        v_dados.DPAGAPPRE                  := reg.DPAGAPPRE;
        v_dados.DEMISPPRE                  := reg.DEMISPPRE;
        v_dados.NNUMEPPRE                  := reg.NNUMEPPRE;
        v_dados.CAMBUCONT                  := reg.CAMBUCONT;
        v_dados.CSIP_CONT                  := reg.CSIP_CONT;
        v_dados.CNOTALOTE                  := reg.CNOTALOTE;
        v_dados.CDESPCONT                  := reg.CDESPCONT;
        v_dados.NNUMEPCON                  := reg.NNUMEPCON;
        v_dados.NNUMETAXA                  := reg.NNUMETAXA;
        v_dados.TIPO                       := reg.TIPO;
        v_dados.CGPAGLOTE                  := reg.CGPAGLOTE;
        v_dados.NNUMEESTAB                 := reg.NNUMEESTAB;
        v_dados.CATENPRES                  := reg.CATENPRES;
        v_dados.CGRUPPRES                  := reg.CGRUPPRES;
        v_dados.CTIPOCONT                  := reg.CTIPOCONT;
        v_dados.NNUMEGLOSA                 := reg.NNUMEGLOSA;
        v_dados.CGLOSALOTE                 := reg.CGLOSALOTE;
        v_dados.NNUMECLCON                 := reg.NNUMECLCON;
        v_dados.CCREDPRES                  := reg.CCREDPRES;
        v_dados.CNATUCPRE                  := reg.CNATUCPRE;
        v_dados.GRUPO_SOLICITANTE          := reg.GRUPO_SOLICITANTE;
        v_dados.REDE_SOLICITANTE           := reg.REDE_SOLICITANTE;
        v_dados.CREDENCIAMENTO_SOLICITANTE := reg.CREDENCIAMENTO_SOLICITANTE;
        v_dados.NNUMECPPRE                 := reg.NNUMECPPRE;
        v_dados.NNUMECPRE                  := reg.NNUMECPRE;
        v_dados.CATOICPRE                  := reg.CATOICPRE;
        v_dados.CCTB_CONGE                 := reg.CCTB_CONGE;
        v_dados.CCODIPRES                  := reg.CCODIPRES;
        v_dados.NNUMECLAPR                 := reg.NNUMECLAPR;
        v_dados.NNUMETCON                  := reg.NNUMETCON;
        v_dados.NNUMEMCON                  := reg.NNUMEMCON;
        v_dados.NNUMEMMCON                 := reg.NNUMEMMCON;
        v_dados.NFACACPRE                  := reg.NFACACPRE;
        v_dados.NLOCAPRES                  := reg.NLOCAPRES;
        v_dados.CCATELOTE                  := reg.CCATELOTE;
        v_dados.NNUMEPACOT                 := reg.NNUMEPACOT;
        v_dados.CTPMNCPRE                  := reg.CTPMNCPRE;
        pipe row (v_dados);
      end loop;

      -- Contas pre-faturadas
      -- Pagamento de medicamentos
      -- ctipopmed da view fica com '>'
      for reg in (select hsscont.nnumeusua,hsscont.nnumetitu nnumetitu_cont,hsscont.nnumeclcon,
                         hsscont.dcriacont,hsscont.ccortcont,hsscont.datencont,hsscont.daltacont,
                         hsscont.cambucont,hsscont.csip_cont,hsscont.cdespcont,hsscont.ctipocont,
                         hsscont.nnumecont,to_char(null) ccodipmed,0 nnumeppre,to_number(null) nnumetaxa,
                         to_number(null) nnumeglosa,to_number(null) nnumecpre,to_char(null) catoicpre,to_number(null) nnumetcon,
                         hssmcon.nnumemcon,to_number(null) nnumemmcon,'MTS' ato,'M' cnatucpre,
                         pkg_util.arredondaABNT(hssmcon.npquamcon*hssmcon.npvalmcon,2) hospitalar,0 honorarios,
                         to_char(null)cnomepmed,'>'ctipopmed,
                         hsslote.nnumeconge,hsslote.nnumelote,hsslote.nprotlote,hsslote.nnumeestab,
                         hsslote.cglosalote,hsslote.dprevlote,hsslote.drecelote,hsslote.cprovlote,
                         hsslote.ctpaglote,hsslote.ccomplote,hsslote.dcomplote,hsslote.cdesclote,
                         hsslote.cnotalote,hsslote.cgpaglote,
                         to_number(nvl(to_char(hsslote.drecelote,'DD'),'01')) dia,
                         nvl(cctb_conge,'S') cctb_conge,
                         finpres.nnumepres,to_number(null) nnumecppre,hsslote.dprevlote dpagappre,hsslote.drecelote demisppre,
                         finpres.ccgc_pres,finpres.nnumeclapr,finpres.ccodipres,finpres.cpesspres,
                         finpres.cnomepres,finpres.cfconpres,finpres.catenpres, finpres.cgruppres,
                         finpres.ccredpres,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres,
                         solicitante.cgruppres grupo_solicitante,solicitante.credepres rede_solicitante, solicitante.ccredpres credenciamento_solicitante,
                         to_number(null) nnumepcon, to_number(null) nfacacpre,13 tipo, hsscont.nlocapres, hsslote.ccatelote,to_number(null) nnumepacot,to_char(null) ctpmncpre
                    from hsscont,hssmcon,estprodu,hsslote,hssconge,finpres,finpres solicitante
                   where hsscont.nnumecont = conta.nnumecont
                     and hsscont.nnumecont = hssmcon.nnumecont
                     and hssmcon.nnumeprodu = estprodu.nnumeprodu
                  -- Se foi lancado como OPME, devera ser considerado independente do tipo do produto
                  -- and decode(ctipoprodu,'O','O','E','O','M','M','T','T','D','T') = 'M'
                     and nvl(hssmcon.nmmatpres,hsscont.nnumepres) = finpres.nnumepres
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.cgpaglote in('C','G')
                     and hsslote.nnumeconge = hssconge.nnumeconge(+)
                     and hsscont.nsolipres = solicitante.nnumepres(+)) loop

        v_dados.NNUMECONT                  := reg.NNUMECONT;
        v_dados.NNUMECONGE                 := reg.NNUMECONGE;
        v_dados.NNUMEUSUA                  := reg.NNUMEUSUA;
        v_dados.NNUMETITU_CONT             := reg.NNUMETITU_CONT;
        v_dados.CREDEPRES                  := reg.CREDEPRES;
        v_dados.CCGC_PRES                  := reg.CCGC_PRES;
        v_dados.DCRIACONT                  := reg.DCRIACONT;
        v_dados.CCORTCONT                  := reg.CCORTCONT;
        v_dados.DATENCONT                  := reg.DATENCONT;
        v_dados.DALTACONT                  := reg.DALTACONT;
        v_dados.DPREVLOTE                  := reg.DPREVLOTE;
        v_dados.DRECELOTE                  := reg.DRECELOTE;
        v_dados.CPROVLOTE                  := reg.CPROVLOTE;
        v_dados.HOSPITALAR                 := reg.HOSPITALAR;
        v_dados.HONORARIOS                 := reg.HONORARIOS;
        v_dados.NNUMEPRES                  := reg.NNUMEPRES;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CCOMPLOTE                  := reg.CCOMPLOTE;
        v_dados.CTIPOPMED                  := reg.CTIPOPMED;
        v_dados.DCOMPLOTE                  := reg.DCOMPLOTE;
        v_dados.CDESCLOTE                  := reg.CDESCLOTE;
        v_dados.DIA                        := reg.DIA;
        v_dados.CPESSPRES                  := reg.CPESSPRES;
        v_dados.CNOMEPRES                  := reg.CNOMEPRES;
        v_dados.NNUMELOTE                  := reg.NNUMELOTE;
        v_dados.NPROTLOTE                  := reg.NPROTLOTE;
        v_dados.CFCONPRES                  := reg.CFCONPRES;
        v_dados.CCODIPMED                  := reg.CCODIPMED;
        v_dados.CNOMEPMED                  := reg.CNOMEPMED;
        v_dados.ATO                        := reg.ATO;
        v_dados.DPAGAPPRE                  := reg.DPAGAPPRE;
        v_dados.DEMISPPRE                  := reg.DEMISPPRE;
        v_dados.NNUMEPPRE                  := reg.NNUMEPPRE;
        v_dados.CAMBUCONT                  := reg.CAMBUCONT;
        v_dados.CSIP_CONT                  := reg.CSIP_CONT;
        v_dados.CNOTALOTE                  := reg.CNOTALOTE;
        v_dados.CDESPCONT                  := reg.CDESPCONT;
        v_dados.NNUMEPCON                  := reg.NNUMEPCON;
        v_dados.NNUMETAXA                  := reg.NNUMETAXA;
        v_dados.TIPO                       := reg.TIPO;
        v_dados.CGPAGLOTE                  := reg.CGPAGLOTE;
        v_dados.NNUMEESTAB                 := reg.NNUMEESTAB;
        v_dados.CATENPRES                  := reg.CATENPRES;
        v_dados.CGRUPPRES                  := reg.CGRUPPRES;
        v_dados.CTIPOCONT                  := reg.CTIPOCONT;
        v_dados.NNUMEGLOSA                 := reg.NNUMEGLOSA;
        v_dados.CGLOSALOTE                 := reg.CGLOSALOTE;
        v_dados.NNUMECLCON                 := reg.NNUMECLCON;
        v_dados.CCREDPRES                  := reg.CCREDPRES;
        v_dados.CNATUCPRE                  := reg.CNATUCPRE;
        v_dados.GRUPO_SOLICITANTE          := reg.GRUPO_SOLICITANTE;
        v_dados.REDE_SOLICITANTE           := reg.REDE_SOLICITANTE;
        v_dados.CREDENCIAMENTO_SOLICITANTE := reg.CREDENCIAMENTO_SOLICITANTE;
        v_dados.NNUMECPPRE                 := reg.NNUMECPPRE;
        v_dados.NNUMECPRE                  := reg.NNUMECPRE;
        v_dados.CATOICPRE                  := reg.CATOICPRE;
        v_dados.CCTB_CONGE                 := reg.CCTB_CONGE;
        v_dados.CCODIPRES                  := reg.CCODIPRES;
        v_dados.NNUMECLAPR                 := reg.NNUMECLAPR;
        v_dados.NNUMETCON                  := reg.NNUMETCON;
        v_dados.NNUMEMCON                  := reg.NNUMEMCON;
        v_dados.NNUMEMMCON                 := reg.NNUMEMMCON;
        v_dados.NFACACPRE                  := reg.NFACACPRE;
        v_dados.NLOCAPRES                  := reg.NLOCAPRES;
        v_dados.CCATELOTE                  := reg.CCATELOTE;
        v_dados.NNUMEPACOT                 := reg.NNUMEPACOT;
        v_dados.CTPMNCPRE                  := reg.CTPMNCPRE;
        pipe row (v_dados);
      end loop;
    end loop;

    for conta in (select hsscont.nnumecont,hsscont.nnumeusua,hsscont.datencont,hsscont.nlocapres, hsslote.dcomplote
                    from hsscont, hsslote
                   where p_Quadro is null
                    and p_IdConta is not null
                    and hsscont.nnumecont = p_IdConta
                    and exists (select nnumecont
                                  from hssmecon
                                 where hssmecon.nnumecont = hsscont.nnumecont)
                    and hsscont.nnumelote = hsslote.nnumelote
                  union all
                  select hsscont.nnumecont,hsscont.nnumeusua,hsscont.datencont,hsscont.nlocapres, hsslote.dcomplote
                    from hsscont, hsslote
                   where p_Quadro = '0'
                    and ((hsscont.nnumecont = p_IdConta) or (p_IdConta is null))
                    and exists (select nnumecont
                                  from hssmecon
                                 where hssmecon.nnumecont = hsscont.nnumecont)
                    and hsscont.nnumelote = hsslote.nnumelote
                    and hsslote.dcomplote >= p_DataInicio
                    and hsslote.dcomplote < p_DataFim +1) loop

      v_habitual := beneficiario.fun_usuario_habitual(conta.nnumeusua,conta.dcomplote,conta.nlocapres);

      -- Órteses e Próteses - Estrutura antiga
      for reg in (select hsscont.nnumeusua,hsscont.nnumetitu nnumetitu_cont,hsscont.nnumeclcon,
                         hsscont.dcriacont,hsscont.ccortcont,hsscont.datencont,hsscont.daltacont,
                         hsscont.cambucont,hsscont.csip_cont,hsscont.cdespcont,hsscont.ctipocont,
                         hsscont.nnumecont,to_char(null)  ccodipmed,0 nnumeppre,to_number(null) nnumetaxa,
                         to_number(null) nnumeglosa,to_number(null) nnumecpre,to_char(null) catoicpre,to_number(null) nnumetcon,
                         to_number(null) nnumemcon,to_number(null) nnumemmcon,'MTS' ato,'M' cnatucpre,
                         nvl(nqoriitmov,0) * nvl(nprecitmov,0) hospitalar,0 honorarios,
                         to_char(null) cnomepmed,'<' ctipopmed,
                         hsslote.nnumeconge,hsslote.nnumelote,hsslote.nprotlote,hsslote.nnumeestab,
                         hsslote.cglosalote,hsslote.dprevlote,hsslote.drecelote,hsslote.cprovlote,
                         hsslote.ctpaglote,hsslote.ccomplote,hsslote.dcomplote,hsslote.cdesclote,
                         hsslote.cnotalote,hsslote.cgpaglote,
                         to_number(nvl(to_char(hsslote.drecelote,'DD'),'01')) dia,
                         nvl(cctb_conge,'S') cctb_conge,
                         hsslote.nnumepres,to_number(null) nnumecppre,hsslote.dprevlote dpagappre,hsslote.drecelote demisppre,
                         finpres.ccgc_pres,finpres.nnumeclapr,finpres.ccodipres,finpres.cpesspres,
                         finpres.cnomepres,finpres.cfconpres,finpres.catenpres, finpres.cgruppres,
                         finpres.ccredpres,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres,
                         solicitante.cgruppres grupo_solicitante,solicitante.credepres rede_solicitante, solicitante.ccredpres credenciamento_solicitante,
                         to_number(null) nnumepcon,  to_number(null) nfacacpre,14 tipo, hsscont.nlocapres, hsslote.ccatelote,to_number(null) nnumepacot, to_char(null) ctpmncpre
                    from hsscont,hssmecon,estitmov,hsslote,hssconge,finpres,finpres solicitante,finconf
                   where hsscont.nnumecont = conta.nnumecont
                     and hsscont.nnumecont = hssmecon.nnumecont
                     and hssmecon.nnumemovim = estitmov.nnumemovim
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.nnumeconge = hssconge.nnumeconge(+)
                     and hsslote.nnumepres = finpres.nnumepres
                     and hsscont.nsolipres = solicitante.nnumepres(+)) loop

        v_dados.NNUMECONT                  := reg.NNUMECONT;
        v_dados.NNUMECONGE                 := reg.NNUMECONGE;
        v_dados.NNUMEUSUA                  := reg.NNUMEUSUA;
        v_dados.NNUMETITU_CONT             := reg.NNUMETITU_CONT;
        v_dados.CREDEPRES                  := reg.CREDEPRES;
        v_dados.CCGC_PRES                  := reg.CCGC_PRES;
        v_dados.DCRIACONT                  := reg.DCRIACONT;
        v_dados.CCORTCONT                  := reg.CCORTCONT;
        v_dados.DATENCONT                  := reg.DATENCONT;
        v_dados.DALTACONT                  := reg.DALTACONT;
        v_dados.DPREVLOTE                  := reg.DPREVLOTE;
        v_dados.DRECELOTE                  := reg.DRECELOTE;
        v_dados.CPROVLOTE                  := reg.CPROVLOTE;
        v_dados.HOSPITALAR                 := reg.HOSPITALAR;
        v_dados.HONORARIOS                 := reg.HONORARIOS;
        v_dados.NNUMEPRES                  := reg.NNUMEPRES;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CCOMPLOTE                  := reg.CCOMPLOTE;
        v_dados.CTIPOPMED                  := reg.CTIPOPMED;
        v_dados.DCOMPLOTE                  := reg.DCOMPLOTE;
        v_dados.CDESCLOTE                  := reg.CDESCLOTE;
        v_dados.DIA                        := reg.DIA;
        v_dados.CPESSPRES                  := reg.CPESSPRES;
        v_dados.CNOMEPRES                  := reg.CNOMEPRES;
        v_dados.NNUMELOTE                  := reg.NNUMELOTE;
        v_dados.NPROTLOTE                  := reg.NPROTLOTE;
        v_dados.CFCONPRES                  := reg.CFCONPRES;
        v_dados.CCODIPMED                  := reg.CCODIPMED;
        v_dados.CNOMEPMED                  := reg.CNOMEPMED;
        v_dados.ATO                        := reg.ATO;
        v_dados.DPAGAPPRE                  := reg.DPAGAPPRE;
        v_dados.DEMISPPRE                  := reg.DEMISPPRE;
        v_dados.NNUMEPPRE                  := reg.NNUMEPPRE;
        v_dados.CAMBUCONT                  := reg.CAMBUCONT;
        v_dados.CSIP_CONT                  := reg.CSIP_CONT;
        v_dados.CNOTALOTE                  := reg.CNOTALOTE;
        v_dados.CDESPCONT                  := reg.CDESPCONT;
        v_dados.NNUMEPCON                  := reg.NNUMEPCON;
        v_dados.NNUMETAXA                  := reg.NNUMETAXA;
        v_dados.TIPO                       := reg.TIPO;
        v_dados.CGPAGLOTE                  := reg.CGPAGLOTE;
        v_dados.NNUMEESTAB                 := reg.NNUMEESTAB;
        v_dados.CATENPRES                  := reg.CATENPRES;
        v_dados.CGRUPPRES                  := reg.CGRUPPRES;
        v_dados.CTIPOCONT                  := reg.CTIPOCONT;
        v_dados.NNUMEGLOSA                 := reg.NNUMEGLOSA;
        v_dados.CGLOSALOTE                 := reg.CGLOSALOTE;
        v_dados.NNUMECLCON                 := reg.NNUMECLCON;
        v_dados.CCREDPRES                  := reg.CCREDPRES;
        v_dados.CNATUCPRE                  := reg.CNATUCPRE;
        v_dados.GRUPO_SOLICITANTE          := reg.GRUPO_SOLICITANTE;
        v_dados.REDE_SOLICITANTE           := reg.REDE_SOLICITANTE;
        v_dados.CREDENCIAMENTO_SOLICITANTE := reg.CREDENCIAMENTO_SOLICITANTE;
        v_dados.NNUMECPPRE                 := reg.NNUMECPPRE;
        v_dados.NNUMECPRE                  := reg.NNUMECPRE;
        v_dados.CATOICPRE                  := reg.CATOICPRE;
        v_dados.CCTB_CONGE                 := reg.CCTB_CONGE;
        v_dados.CCODIPRES                  := reg.CCODIPRES;
        v_dados.NNUMECLAPR                 := reg.NNUMECLAPR;
        v_dados.NNUMETCON                  := reg.NNUMETCON;
        v_dados.NNUMEMCON                  := reg.NNUMEMCON;
        v_dados.NNUMEMMCON                 := reg.NNUMEMMCON;
        v_dados.NFACACPRE                  := reg.NFACACPRE;
        v_dados.NLOCAPRES                  := reg.NLOCAPRES;
        v_dados.CCATELOTE                  := reg.CCATELOTE;
        v_dados.NNUMEPACOT                 := reg.NNUMEPACOT;
        v_dados.CTPMNCPRE                  := reg.CTPMNCPRE;
        pipe row (v_dados);
      end loop;
    end loop;

    for conta in (select hsscont.nnumecont,hsscont.nnumeusua,hsscont.datencont,hsscont.nlocapres, hsslote.dcomplote
                    from hsscont, hsslote, hssconf
                   where hssconf.copmeconf = '2'
                     and p_Quadro is null
                     and p_IdConta is not null
                     and hsscont.nnumecont = p_IdConta
                     and exists (select nnumecont
                                   from hssmmcon
                                  where hssmmcon.nnumecont = hsscont.nnumecont
                                    and hssmmcon.cfornmmcon = 'S')
                     and hsscont.nnumelote = hsslote.nnumelote
                  union all
                  select hsscont.nnumecont,hsscont.nnumeusua,hsscont.datencont,hsscont.nlocapres, hsslote.dcomplote
                    from hsscont, hsslote, hssconf
                   where hssconf.copmeconf = '2'
                     and p_Quadro = '0'
                     and ((hsscont.nnumecont = p_IdConta) or (p_IdConta is null))
                     and exists (select nnumecont
                                   from hssmmcon
                                  where hssmmcon.nnumecont = hsscont.nnumecont
                                    and hssmmcon.cfornmmcon = 'S')
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.dcomplote >= p_DataInicio
                     and hsslote.dcomplote < p_DataFim +1) loop

      v_habitual := beneficiario.fun_usuario_habitual(conta.nnumeusua,conta.dcomplote,conta.nlocapres);

      -- Órteses e Próteses - Estrutura nova
      for reg in (select hsscont.nnumeusua,hsscont.nnumetitu nnumetitu_cont,hsscont.nnumeclcon,
                         hsscont.dcriacont,hsscont.ccortcont,hsscont.datencont,hsscont.daltacont,
                         hsscont.cambucont,hsscont.csip_cont,hsscont.cdespcont,hsscont.ctipocont,
                         hsscont.nnumecont,to_char(null) ccodipmed,0 nnumeppre,to_number(null) nnumetaxa,
                         to_number(null) nnumeglosa,to_number(null) nnumecpre,to_char(null) catoicpre,to_number(null) nnumetcon,
                         to_number(null) nnumemcon,hssmmcon.nnumemmcon,'MTS' ato,'M' cnatucpre,
                         pkg_util.arredondaABNT(nvl(npquammcon,0) * nvl(npvalmmcon,0),2) hospitalar,0 honorarios,
                         to_char(null) cnomepmed,'<' ctipopmed,
                         hsslote.nnumeconge,hsslote.nnumelote,hsslote.nprotlote,hsslote.nnumeestab,
                         hsslote.cglosalote,hsslote.dprevlote,hsslote.drecelote,hsslote.cprovlote,
                         hsslote.ctpaglote,hsslote.ccomplote,hsslote.dcomplote,hsslote.cdesclote,
                         hsslote.cnotalote,hsslote.cgpaglote,
                         to_number(nvl(to_char(hsslote.drecelote,'DD'),'01')) dia,
                         nvl(cctb_conge,'S') cctb_conge,
                         finpres.nnumepres,to_number(null) nnumecppre,hsslote.dprevlote dpagappre,hsslote.drecelote demisppre,
                         finpres.ccgc_pres,finpres.nnumeclapr,finpres.ccodipres,finpres.cpesspres,
                         finpres.cnomepres,finpres.cfconpres,finpres.catenpres, finpres.cgruppres,
                         finpres.ccredpres,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres,
                         solicitante.cgruppres grupo_solicitante,solicitante.credepres rede_solicitante, solicitante.ccredpres credenciamento_solicitante,
                         to_number(null) nnumepcon, to_number(null) nfacacpre,14 tipo, hsscont.nlocapres, hsslote.ccatelote,to_number(null) nnumepacot, to_char(null) ctpmncpre
                    from hsscont,hssmmcon,estprodu,hsslote,hssconge,finpres,finpres solicitante
                   where hsscont.nnumecont = conta.nnumecont
                     and hsscont.nnumecont = hssmmcon.nnumecont
                     and hssmmcon.nnumeprodu = estprodu.nnumeprodu
                     and nvl(nomatpres,hsslote.nnumepres) = finpres.nnumepres
                     and hssmmcon.cfornmmcon = 'S'
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.nnumeconge = hssconge.nnumeconge(+)
                     and hsscont.nsolipres = solicitante.nnumepres(+)) loop

        v_dados.NNUMECONT                  := reg.NNUMECONT;
        v_dados.NNUMECONGE                 := reg.NNUMECONGE;
        v_dados.NNUMEUSUA                  := reg.NNUMEUSUA;
        v_dados.NNUMETITU_CONT             := reg.NNUMETITU_CONT;
        v_dados.CREDEPRES                  := reg.CREDEPRES;
        v_dados.CCGC_PRES                  := reg.CCGC_PRES;
        v_dados.DCRIACONT                  := reg.DCRIACONT;
        v_dados.CCORTCONT                  := reg.CCORTCONT;
        v_dados.DATENCONT                  := reg.DATENCONT;
        v_dados.DALTACONT                  := reg.DALTACONT;
        v_dados.DPREVLOTE                  := reg.DPREVLOTE;
        v_dados.DRECELOTE                  := reg.DRECELOTE;
        v_dados.CPROVLOTE                  := reg.CPROVLOTE;
        v_dados.HOSPITALAR                 := reg.HOSPITALAR;
        v_dados.HONORARIOS                 := reg.HONORARIOS;
        v_dados.NNUMEPRES                  := reg.NNUMEPRES;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CCOMPLOTE                  := reg.CCOMPLOTE;
        v_dados.CTIPOPMED                  := reg.CTIPOPMED;
        v_dados.DCOMPLOTE                  := reg.DCOMPLOTE;
        v_dados.CDESCLOTE                  := reg.CDESCLOTE;
        v_dados.DIA                        := reg.DIA;
        v_dados.CPESSPRES                  := reg.CPESSPRES;
        v_dados.CNOMEPRES                  := reg.CNOMEPRES;
        v_dados.NNUMELOTE                  := reg.NNUMELOTE;
        v_dados.NPROTLOTE                  := reg.NPROTLOTE;
        v_dados.CFCONPRES                  := reg.CFCONPRES;
        v_dados.CCODIPMED                  := reg.CCODIPMED;
        v_dados.CNOMEPMED                  := reg.CNOMEPMED;
        v_dados.ATO                        := reg.ATO;
        v_dados.DPAGAPPRE                  := reg.DPAGAPPRE;
        v_dados.DEMISPPRE                  := reg.DEMISPPRE;
        v_dados.NNUMEPPRE                  := reg.NNUMEPPRE;
        v_dados.CAMBUCONT                  := reg.CAMBUCONT;
        v_dados.CSIP_CONT                  := reg.CSIP_CONT;
        v_dados.CNOTALOTE                  := reg.CNOTALOTE;
        v_dados.CDESPCONT                  := reg.CDESPCONT;
        v_dados.NNUMEPCON                  := reg.NNUMEPCON;
        v_dados.NNUMETAXA                  := reg.NNUMETAXA;
        v_dados.TIPO                       := reg.TIPO;
        v_dados.CGPAGLOTE                  := reg.CGPAGLOTE;
        v_dados.NNUMEESTAB                 := reg.NNUMEESTAB;
        v_dados.CATENPRES                  := reg.CATENPRES;
        v_dados.CGRUPPRES                  := reg.CGRUPPRES;
        v_dados.CTIPOCONT                  := reg.CTIPOCONT;
        v_dados.NNUMEGLOSA                 := reg.NNUMEGLOSA;
        v_dados.CGLOSALOTE                 := reg.CGLOSALOTE;
        v_dados.NNUMECLCON                 := reg.NNUMECLCON;
        v_dados.CCREDPRES                  := reg.CCREDPRES;
        v_dados.CNATUCPRE                  := reg.CNATUCPRE;
        v_dados.GRUPO_SOLICITANTE          := reg.GRUPO_SOLICITANTE;
        v_dados.REDE_SOLICITANTE           := reg.REDE_SOLICITANTE;
        v_dados.CREDENCIAMENTO_SOLICITANTE := reg.CREDENCIAMENTO_SOLICITANTE;
        v_dados.NNUMECPPRE                 := reg.NNUMECPPRE;
        v_dados.NNUMECPRE                  := reg.NNUMECPRE;
        v_dados.CATOICPRE                  := reg.CATOICPRE;
        v_dados.CCTB_CONGE                 := reg.CCTB_CONGE;
        v_dados.CCODIPRES                  := reg.CCODIPRES;
        v_dados.NNUMECLAPR                 := reg.NNUMECLAPR;
        v_dados.NNUMETCON                  := reg.NNUMETCON;
        v_dados.NNUMEMCON                  := reg.NNUMEMCON;
        v_dados.NNUMEMMCON                 := reg.NNUMEMMCON;
        v_dados.NFACACPRE                  := reg.NFACACPRE;
        v_dados.NLOCAPRES                  := reg.NLOCAPRES;
        v_dados.CCATELOTE                  := reg.CCATELOTE;
        v_dados.NNUMEPACOT                 := reg.NNUMEPACOT;
        v_dados.CTPMNCPRE                  := reg.CTPMNCPRE;
        pipe row (v_dados);
      end loop;
    end loop;

    --Contas de Glosas de reembolso de usuario, caso não tenha não efetuar o SQL.
    for conta in (select hsscont.nnumecont
                    from hsscont, hsslote
                   where p_Quadro is null
                     and p_IdConta is not null
                     and hsscont.nnumecont = p_IdConta
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.cgpaglote = 'R'
                     and hsslote.cglosalote = '4'
                  union all
                  select hsscont.nnumecont
                    from hsscont, hsslote
                   where p_Quadro = '0'
                     and ((hsscont.nnumecont = p_IdConta) or (p_IdConta is null))
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.cgpaglote = 'R'
                     and hsslote.cglosalote = '4'
                     and hsslote.dcomplote >= p_DataInicio
                     and hsslote.dcomplote < p_DataFim +1) loop

      -- Glosa de reembolso de usuários para lotes com destaque das glosas
      for reg in (select nnumecont,nnumeconge,cctb_conge,nnumeusua,nnumetitu_cont nnumetitu_cont,
                         nvl(credepres,'C') credepres, ccgc_pres,
                         dcriacont,ccortcont,datencont,daltacont,dprevlote,drecelote,cprovlote,
                         round( decode(tipo_glosa,'P',0    ,total),2) hospitalar,
                         round( decode(tipo_glosa,'P',total,0    ),2) honorarios,nnumeclapr,ccodipres,
                         nnumepres,ctpaglote,ctipopmed,ccomplote,dcomplote,cdesclote,
                         to_number(nvl(to_char(drecelote,'DD'),'01')) dia, cpesspres,'REEMBOLSO DE USUARIOS' cnomepres,
                         nnumelote,nprotlote,cfconpres,ccodipmed,cnomepmed,tipo_glosa ato,
                         dprevlote dpagappre,drecelote demisppre,0 nnumeppre,cambucont,csip_cont,cnotalote,cdespcont,to_number(null) nnumepcon,to_number(null) nnumetaxa,15 tipo,cgpaglote, nnumeestab, catenpres, cgruppres, ctipocont, to_number(null) nnumeglosa,
                         cglosalote,nnumeclcon,ccredpres,citemglosa cnatucpre, grupo_solicitante,rede_solicitante,credenciamento_solicitante,
                         to_number(null) nnumecppre, to_number(null) nnumecpre, to_char(null) catoicpre,to_number(null) nnumetcon,to_number(null) nnumemcon,to_number(null) nnumemmcon,
                         ccatelote,ctpmncpre
                    from table (PKG_REG_AUXILIARES.eventos_glosados(p_DataInicio,p_DataFim,conta.nnumecont,p_Quadro)) eventos_glosados
                   where eventos_glosados.cgpaglote = 'R'
                     and eventos_glosados.cglosalote = '4') loop

        v_dados.NNUMECONT                  := reg.NNUMECONT;
        v_dados.NNUMECONGE                 := reg.NNUMECONGE;
        v_dados.NNUMEUSUA                  := reg.NNUMEUSUA;
        v_dados.NNUMETITU_CONT             := reg.NNUMETITU_CONT;
        v_dados.CREDEPRES                  := reg.CREDEPRES;
        v_dados.CCGC_PRES                  := reg.CCGC_PRES;
        v_dados.DCRIACONT                  := reg.DCRIACONT;
        v_dados.CCORTCONT                  := reg.CCORTCONT;
        v_dados.DATENCONT                  := reg.DATENCONT;
        v_dados.DALTACONT                  := reg.DALTACONT;
        v_dados.DPREVLOTE                  := reg.DPREVLOTE;
        v_dados.DRECELOTE                  := reg.DRECELOTE;
        v_dados.CPROVLOTE                  := reg.CPROVLOTE;
        v_dados.HOSPITALAR                 := reg.HOSPITALAR;
        v_dados.HONORARIOS                 := reg.HONORARIOS;
        v_dados.NNUMEPRES                  := reg.NNUMEPRES;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CTPAGLOTE                  := reg.CTPAGLOTE;
        v_dados.CCOMPLOTE                  := reg.CCOMPLOTE;
        v_dados.CTIPOPMED                  := reg.CTIPOPMED;
        v_dados.DCOMPLOTE                  := reg.DCOMPLOTE;
        v_dados.CDESCLOTE                  := reg.CDESCLOTE;
        v_dados.DIA                        := reg.DIA;
        v_dados.CPESSPRES                  := reg.CPESSPRES;
        v_dados.CNOMEPRES                  := reg.CNOMEPRES;
        v_dados.NNUMELOTE                  := reg.NNUMELOTE;
        v_dados.NPROTLOTE                  := reg.NPROTLOTE;
        v_dados.CFCONPRES                  := reg.CFCONPRES;
        v_dados.CCODIPMED                  := reg.CCODIPMED;
        v_dados.CNOMEPMED                  := reg.CNOMEPMED;
        v_dados.ATO                        := reg.ATO;
        v_dados.DPAGAPPRE                  := reg.DPAGAPPRE;
        v_dados.DEMISPPRE                  := reg.DEMISPPRE;
        v_dados.NNUMEPPRE                  := reg.NNUMEPPRE;
        v_dados.CAMBUCONT                  := reg.CAMBUCONT;
        v_dados.CSIP_CONT                  := reg.CSIP_CONT;
        v_dados.CNOTALOTE                  := reg.CNOTALOTE;
        v_dados.CDESPCONT                  := reg.CDESPCONT;
        v_dados.NNUMEPCON                  := reg.NNUMEPCON;
        v_dados.NNUMETAXA                  := reg.NNUMETAXA;
        v_dados.TIPO                       := reg.TIPO;
        v_dados.CGPAGLOTE                  := reg.CGPAGLOTE;
        v_dados.NNUMEESTAB                 := reg.NNUMEESTAB;
        v_dados.CATENPRES                  := reg.CATENPRES;
        v_dados.CGRUPPRES                  := reg.CGRUPPRES;
        v_dados.CTIPOCONT                  := reg.CTIPOCONT;
        v_dados.NNUMEGLOSA                 := reg.NNUMEGLOSA;
        v_dados.CGLOSALOTE                 := reg.CGLOSALOTE;
        v_dados.NNUMECLCON                 := reg.NNUMECLCON;
        v_dados.CCREDPRES                  := reg.CCREDPRES;
        v_dados.CNATUCPRE                  := reg.CNATUCPRE;
        v_dados.GRUPO_SOLICITANTE          := reg.GRUPO_SOLICITANTE;
        v_dados.REDE_SOLICITANTE           := reg.REDE_SOLICITANTE;
        v_dados.CREDENCIAMENTO_SOLICITANTE := reg.CREDENCIAMENTO_SOLICITANTE;
        v_dados.NNUMECPPRE                 := reg.NNUMECPPRE;
        v_dados.NNUMECPRE                  := reg.NNUMECPRE;
        v_dados.CATOICPRE                  := reg.CATOICPRE;
        v_dados.CCTB_CONGE                 := reg.CCTB_CONGE;
        v_dados.CCODIPRES                  := reg.CCODIPRES;
        v_dados.NNUMECLAPR                 := reg.NNUMECLAPR;
        v_dados.NNUMETCON                  := reg.NNUMETCON;
        v_dados.NNUMEMCON                  := reg.NNUMEMCON;
        v_dados.NNUMEMMCON                 := reg.NNUMEMMCON;
        v_dados.CCATELOTE                  := reg.CCATELOTE;
        v_dados.CTPMNCPRE                  := reg.CTPMNCPRE;
        pipe row (v_dados);
      end loop;
    end loop;

  end eventos_conhecidos;

  function ctb_ec_2009 (p_DataInicio in Date default null, p_DataFim in Date default null, p_IdConta in number default null, p_Quadro in varchar2 default null) return typ_tb_ctb_ec_2009 pipelined as
    v_dados          typ_ctb_ec_2009;
    v_cctbatointer   varchar2(1);
    v_dsip_conf      date;
    v_catocconf      varchar2(1);
    v_nnumetitu_cont number;

    --cursor DadosUsuarios
    v_nnumeusua     hssusua.nnumeusua%type;
    v_ccodiusua     hssusua.ccodiusua%type;
    v_cnomeusua     hssusua.cnomeusua%type;
    v_c_cpfusua     hssusua.c_cpfusua%type;
    v_ntituusua     hssusua.ntituusua%type;
    v_cans_usua     hssusua.cans_usua%type;
    v_cdespcont     varchar2(1);
    v_ndia_venci    number;
    v_nnumeestab    number;
    v_nnumepsaud    number;
    v_cbenetitu     hsstitu.cbenetitu%type;
    v_nnumeconge    number;
    v_ccodititu     hsstitu.ccodititu%type;
    v_nnumetitu     number;
    v_cans_titu     hsstitu.cans_titu%type;
    v_cnatutitu     hsstitu.cnatutitu%type;
    v_nnumeplan     number;
    v_beneficiario  varchar2(1);
    v_ccodiplan     hssplan.ccodiplan%type;
    v_cans_plan     hssplan.cans_plan%type;
    v_ccobeplan     hssplan.ccobeplan%type;
    v_clei_plan     hssplan.clei_plan%type;
    v_cmodaplan     hssplan.cmodaplan%type;
    v_crazaempr     hssempr.crazaempr%type;
    v_c_cgcempr     hssempr.c_cgcempr%type;
    vDataComp       date;
    v_modalidade_prestador varchar2(1);

    cursor cr_DadosUsuarios (p_idusuaio number, p_cdespcont varchar2, pDataComp date, p_nlocapres number, p_idConta number) is
      select hssusua.nnumeusua, hssusua.ccodiusua, hssusua.cnomeusua, hssusua.c_cpfusua, hssusua.ntituusua, hssusua.cans_usua,
           decode(cbenetitu,'5','5',decode(hssusua.nnumeusua,null,'9',nvl(decode(p_cdespcont,'5','5','O','5','T','5','F','5'),cbenetitu))) cdespcont,
           nvl(hssusua.ndia_venci,hsstitu.ndia_venci) ndia_venci,
           hsstitu.nnumeestab,hsstitu.nnumepsaud,hsstitu.cbenetitu,hsstitu.nnumeconge,
           hsstitu.ccodititu,hsstitu.nnumetitu,hsstitu.cans_titu,
           case
            when beneficiario.fun_usuario_habitual(p_idusuaio, pDataComp ,p_nlocapres) = 'S' then
              substr(fun_conf_habitual (p_idConta, p_idusuaio, pDataComp, 'NATUREZA'),1,2)
            else
              cnatutitu
           end natureza,
           hssplan.nnumeplan, decode(cbenetitu,'1','B','2','B','3',decode(beneficiario.fun_usuario_habitual(hssusua.nnumeusua, pDataComp, p_nlocapres),'S','H','C'),'5','5','6','F') beneficiario,
           hssplan.ccodiplan,hssplan.cans_plan,
           case
            when beneficiario.fun_usuario_habitual(p_idusuaio, pDataComp ,p_nlocapres) = 'S' then
              substr(fun_conf_habitual (p_idConta, p_idusuaio, pDataComp, 'COBERTURA'),1,2)
            else
              ccobeplan
           end ccobeplan,
           case
            when beneficiario.fun_usuario_habitual(p_idusuaio, pDataComp ,p_nlocapres) = 'S' then
              substr(fun_conf_habitual (p_idConta, p_idusuaio, pDataComp, 'LEI'),1,2)
            else
              clei_plan
           end clei_plan,
           case
           when beneficiario.fun_usuario_habitual(p_idusuaio, pDataComp ,p_nlocapres) = 'S' then
             substr(fun_conf_habitual (p_idConta, p_idusuaio, pDataComp, 'MODALIDADE'),1,2)
           else
             cmodaplan
           end cmodaplan,
           hssempr.crazaempr,hssempr.c_cgcempr
      from hssusua, hsstitu , hssplan, hssempr
     where hssusua.nnumeusua = p_idusuaio
       and hssusua.nnumetitu = hsstitu.nnumetitu
       and hssusua.nnumeplan = hssplan.nnumeplan
       and hsstitu.nnumeempr = hssempr.nnumeempr(+)
    union
    select null nnumeusua, '' ccodiusua, '' cnomeusua, '' c_cpfusua, null ntituusua, '' cans_usua, '9' cdespcont,
           null ndia_venci, null nnumeestab, null numepsaud, '' cbenetitu, null nnumeconge,
           '' ccodititu, null nnumetitu, '' cans_titu, '' natureza, null numeplan, '' beneficiario,
           '' ccodiplan, '' ans_plan, '' ccobeplan, '' clei_plan, '' cmodaplan, '' crazaempr, ''c_cgcempr
      from dual
     where p_idusuaio is null;

  begin
    v_cctbatointer := nvl(parametro_string('CCTB_ATO_INTER'),'1');
    select dsip_conf , catocconf into v_dsip_conf, v_catocconf from hssconf;

    for reg in (select ccomplote, dcomplote, cdesclote,
                       decode(ccomplote,to_char(drecelote,'MM/YYYY'),drecelote,last_day(to_date('01/'||ccomplote,'DD/MM/YYYY'))) data_lancamento,
                       decode(ctipopmed,'<',ec.hospitalar,
                                        '>',ec.hospitalar,
                                        '=',ec.hospitalar,
                                        ec.honorarios) honorarios,
                       case
                         when ec.credepres = 'T' then
                           'W'
                         when ec.cambucont in ('A','1','2','3','4','5','6') then
                           decode(case
                                    when v_dsip_conf is null or v_dsip_conf > to_date('01/'||ccomplote,'DD/MM/YYYY') then
                                      csip_cont
                                    else
                                      decode(ctipopmed,'<',csip_cont,'>',csip_cont,'=',csip_cont,ctipopmed)
                                    end,
                                            'C','1',
                                            'N','2','H','2','R','2','O','2','BB','2','CU','2','CM','2','CD','2',
                                            'HG','2','CL','2','ET','2','SO','2','UT','2','UI','2','US','2','UM','2',
                                            'K','3','V','3','X','3','Y','3','*','3','Z','3','J','3',
                                            '&','3','$','3','U','3','B','3','%','3','@','3','#','3','E','3','º','3',
                                            'M','4','L','4','Q','4','G','4','P','4','S','4','HA','4','HC','4','ID','4','TA','4',
                                            'F','5','T','5','[','5',
                                            'D','Z',
                                            'A','6','<','6','>','6','=','6','I','6','SF','6','SA','6','SN','6','ST','6','SP','6',
                                            '1','F','2','G','ER','G','3','H','4','I','5','J','6','K',
                                            '7','L','RS','L','RD','L','9','M','8','N','AE','N','PO','N','PU','N')
                         when ec.cambucont = 'I' then
                           decode(ctipopmed,'C','7','I','7','A','7','CB','7','FF','7','IC','7','IM','7','LT','7','RA','7','VA','7',
                                            'N','8','H','8','R','8','O','8',
                                            'K','8','V','8','X','8','Y','8',
                                            '*','8','Z','8','J','8','&','8','$','8','º','8',
                                            'U','8','B','8','%','8','@','8',
                                            '#','8','E','8',
                                            'M','9','L','9','Q','9','G','9',
                                            'P','9','S','9','F','9','T','9',
                                            '[','9',
                                            '<','0',
                                            '2','G',
                                            '>','X',
                                            '=','T','D','Y')
                       end tipo_despesa,
                       ec.nnumeconge, ec.nnumeestab, ec.cctb_conge,
                       ec.nnumecont, ec.nnumepcon, ec.nnumetaxa, dcriacont, ccortcont, datencont, daltacont, ec.cambucont, ec.csip_cont,
                       ec.nnumepres,ec.cnomepres,ec.cpesspres, ec.catenpres, ec.ccodipres, ec.ccredpres,
                       retorna_nota_prestador(ec.nnumelote,ec.nnumepres) nota_prestador,nprotlote,nnumelote, dprevlote, ctpaglote, ec.ctipopmed,
                       cdespcont,
                       decode(ec.cgpaglote,'R','R',ec.credepres) rede, ec.ccgc_pres,
                       ec.nnumetitu_cont,ec.cgpaglote,
                       tipo,drecelote, ec.cgruppres,ccodipmed,cnomepmed,ctipocont, ec.nnumeglosa,
                       ec.cglosalote, ec.nnumeclcon,
                       case
                       when v_catocconf = '1' then
                         case
                         when ec.catoicpre is not null then  -- Quando vem indicado no PTU A500 o ato deve ser usado o mesmo apontado pela origem. Campo 31 do A504 - CD_ATO
                           ec.catoicpre
                         when ec.ccredpres in ('O','B','M') or ec.credepres in ('I','P','H')  then --Cooperados, Intercâmbio, Habitual ou Rede Própria
                           Case when ec.ato in ('P','1','2','3','4','A','I') then --Tudo relacionado a procedimento. Não dá para separar o custo porque existem casos onde se paga honorario e se cobra custo e vice versa
                             '1'
                           else
                             '2'
                           end
                         when ec.credenciamento_solicitante in ('O','B','M') or ec.rede_solicitante in ('I','P','H')  then -- O solicitante é Cooperados, Intercâmbio, Habitual ou Rede Própria
                             '2'
                         else
                           '7'
                         end
                       when v_catocconf = '3' then
                         case
                         when ec.catoicpre is not null then  -- Quando vem indicado no PTU A500 o ato deve ser usado o mesmo apontado pela origem. Campo 31 do A504 - CD_ATO
                           ec.catoicpre
                         when ec.credepres = 'P' and substr(somente_numeros_string(ec.ccgc_pres),1,8) <> substr(cnpj_operadora(),1,8) then --Rede Própria, mas diferente cnpj
                           '2'
                         when ec.ccredpres in ('O','B','M') or ec.credepres in ('I','P','H')  then --Cooperados, Intercâmbio, Habitual ou Rede Própria
                           '1'
                         when ec.ccredpres = 'S' and ec.cgruppres <> 'M'  then
                           '2' -- O solicitante é Cooperados, Intercâmbio, Habitual ou Rede Própria e o executante é um credenciado não médico (Psicologo,fonoaudiologo, etc..)
                         else
                           '7'
                         end
                       when v_catocconf = '4' then
                         case
                         when ec.ccredpres in ('O','B','M') or ec.credepres in ('I','P','H')  then --Cooperados, Intercâmbio, Habitual ou Rede Própria
                           '1'
                         when ec.credenciamento_solicitante in ('O','B','M') or ec.rede_solicitante in ('I','P','H')  then -- O solicitante é Cooperados, Intercâmbio, Habitual ou Rede Própria
                           '2'
                         else
                           '7'
                         end
                       else
                         case
                         when ec.catoicpre is not null then  -- Quando vem indicado no PTU A500 o ato deve ser usado o mesmo apontado pela origem. Campo 31 do A504 - CD_ATO
                           ec.catoicpre
                         when ec.ccredpres in ('O','B','M') or (ec.credepres = 'P') then --Cooperados ou Rede Própria
                           '1'
                         when ec.credepres in ('I','H') then --Intercâmbio ou Habitual
                           v_cctbatointer
                         when (ec.credenciamento_solicitante in ('O','B','M') or ec.rede_solicitante in ('I','P','H')) and ec.ccredpres = 'S' and ec.cgruppres <> 'M'  then
                           '2' -- O solicitante é Cooperados, Intercâmbio, Habitual ou Rede Própria e o executante é um credenciado não médico (Psicologo,fonoaudiologo, etc..)
                         else
                           '7'
                         end
                       end Ato_Cooperativo, ec.ato,
                       ec.nnumecppre, ec.nnumeclapr, ec.nnumeppre, ec.dpagappre, ec.demisppre, ec.nnumecpre,
                       ec.cprovlote, ec.nnumetcon, ec.nnumemcon, ec.nnumemmcon, ec.nnumeusua, ec.nfacacpre, ec.nlocapres, ec.ccatelote, ec.nnumepacot, ec.ctpmncpre, ec.norigcpre,
                       ec.nnumea550r
                  from table (PKG_REG_AUXILIARES.eventos_conhecidos(p_DataInicio,p_DataFim,p_IdConta,p_Quadro)) ec
                 where ec.nnumetitu_cont is null) loop

      if (p_quadro is null) or ((p_quadro is not null) and (reg.cctb_conge = 'S')) then

        --Pego a competencia original do lote, pois o DCOMPLOTE da package, caso a conta já tenha sido cobrada inicialmente e esteja sendo glosada em outro pagamento,
        --é na verdade a data de emissão do pagamento atual.
        select hsslote.dcomplote into vDataComp
          from hsscont, hsslote
         where hsscont.nnumecont = reg.NNUMECONT
           and hsscont.nnumelote = hsslote.nnumelote;

        if reg.nnumea550r is not null then
          vDataComp := reg.datencont;
        end if;

        open cr_DadosUsuarios(reg.nnumeusua,reg.cdespcont,vDataComp,reg.nlocapres,reg.nnumecont);
        fetch cr_DadosUsuarios into v_nnumeusua,v_ccodiusua,v_cnomeusua,v_c_cpfusua,v_ntituusua,
                                    v_cans_usua,v_cdespcont,v_ndia_venci,v_nnumeestab,v_nnumepsaud,
                                    v_cbenetitu,v_nnumeconge,v_ccodititu,v_nnumetitu,v_cans_titu,
                                    v_cnatutitu,v_nnumeplan,v_beneficiario,v_ccodiplan,v_cans_plan,
                                    v_ccobeplan,v_clei_plan,v_cmodaplan,v_crazaempr,v_c_cgcempr;
        close cr_DadosUsuarios;

        v_dados.CCOMPLOTE            := reg.CCOMPLOTE;
        v_dados.DCOMPLOTE            := reg.DCOMPLOTE;
        v_dados.CDESCLOTE            := reg.CDESCLOTE;
        v_dados.DATA_LANCAMENTO      := reg.DATA_LANCAMENTO;
        v_dados.HONORARIOS           := reg.HONORARIOS;
        v_dados.TIPO_DESPESA         := reg.TIPO_DESPESA;
        v_dados.BENEFICIARIO         := v_BENEFICIARIO;
        v_dados.MODALIDADE           := v_CMODAPLAN;
        v_dados.LEI                  := v_CLEI_PLAN;
        v_dados.NATUREZA             := v_CNATUTITU;
        v_dados.COBERTURA            := v_CCOBEPLAN;
        v_dados.NNUMECONGE           := reg.NNUMECONGE;
        v_dados.NNUMEESTAB           := reg.NNUMEESTAB;
        v_dados.CCTB_CONGE           := reg.CCTB_CONGE;
        v_dados.CCODIPLAN            := v_CCODIPLAN;
        v_dados.CANS_PLAN            := v_CANS_PLAN;
        v_dados.CANS_USUA            := v_CANS_USUA;
        v_dados.CANS_TITU            := v_CANS_TITU;
        v_dados.NNUMECONT            := reg.NNUMECONT;
        v_dados.NNUMEPCON            := reg.NNUMEPCON;
        v_dados.NNUMETAXA            := reg.NNUMETAXA;
        v_dados.DCRIACONT            := reg.DCRIACONT;
        v_dados.CCORTCONT            := reg.CCORTCONT;
        v_dados.DATENCONT            := reg.DATENCONT;
        v_dados.DALTACONT            := reg.DALTACONT;
        v_dados.CAMBUCONT            := reg.CAMBUCONT;
        v_dados.CSIP_CONT            := reg.CSIP_CONT;
        v_dados.NNUMEPRES            := reg.NNUMEPRES;
        v_dados.CNOMEPRES            := reg.CNOMEPRES;
        v_dados.CPESSPRES            := reg.CPESSPRES;
        v_dados.CATENPRES            := reg.CATENPRES;
        v_dados.CCODIPRES            := reg.CCODIPRES;
        v_dados.CCREDPRES            := reg.CCREDPRES;
        v_dados.NOTA_PRESTADOR       := reg.NOTA_PRESTADOR;
        v_dados.NPROTLOTE            := reg.NPROTLOTE;
        v_dados.NNUMELOTE            := reg.NNUMELOTE;
        v_dados.DPREVLOTE            := reg.DPREVLOTE;
        v_dados.CTPAGLOTE            := reg.CTPAGLOTE;
        v_dados.CTIPOPMED            := reg.CTIPOPMED;
        v_dados.CDESPCONT            := v_CDESPCONT;
        v_dados.REDE                 := reg.REDE;
        v_dados.CCGC_PRES            := reg.CCGC_PRES;
        v_dados.CCODITITU            := v_CCODITITU;
        v_dados.NNUMETITU            := v_NNUMETITU;
        v_dados.CNOMEUSUA            := v_CNOMEUSUA;
        v_dados.C_CPFUSUA            := v_C_CPFUSUA;
        v_dados.NTITUUSUA            := v_NTITUUSUA;
        v_dados.NNUMEUSUA            := v_NNUMEUSUA;
        v_dados.CCODIUSUA            := v_CCODIUSUA;
        v_dados.CRAZAEMPR            := v_CRAZAEMPR;
        v_dados.C_CGCEMPR            := v_C_CGCEMPR;
        v_dados.NNUMETITU_CONT       := reg.NNUMETITU_CONT;
        v_dados.CGPAGLOTE            := reg.CGPAGLOTE;
        v_dados.TIPO                 := reg.TIPO;
        v_dados.DRECELOTE            := reg.DRECELOTE;
        v_dados.CGRUPPRES            := reg.CGRUPPRES;
        v_dados.NDIA_VENCI           := v_NDIA_VENCI;
        v_dados.CCODIPMED            := reg.CCODIPMED;
        v_dados.CNOMEPMED            := reg.CNOMEPMED;
        v_dados.CTIPOCONT            := reg.CTIPOCONT;
        v_dados.NNUMEGLOSA           := reg.NNUMEGLOSA;
        v_dados.CGLOSALOTE           := reg.CGLOSALOTE;
        v_dados.CONGENERE_TITU       := v_NNUMECONGE;
        v_dados.NNUMECLCON           := reg.NNUMECLCON;
        v_dados.CBENETITU            := v_CBENETITU;
        v_dados.ATO_COOPERATIVO      := reg.ATO_COOPERATIVO;
        v_dados.ATO                  := reg.ATO;
        v_dados.NNUMECPPRE           := reg.NNUMECPPRE;
        v_dados.NNUMECLAPR           := reg.NNUMECLAPR;
        v_dados.NNUMEPPRE            := reg.NNUMEPPRE;
        v_dados.DPAGAPPRE            := reg.DPAGAPPRE;
        v_dados.DEMISPPRE            := reg.DEMISPPRE;
        v_dados.NNUMECPRE            := reg.NNUMECPRE;
        v_dados.NNUMEPSAUD           := v_NNUMEPSAUD;
        v_dados.ESTAB_TITU           := v_NNUMEESTAB;
        v_dados.NNUMEPLAN            := v_NNUMEPLAN;
        v_dados.CPROVLOTE            := reg.CPROVLOTE;
        v_dados.NNUMETCON            := reg.NNUMETCON;
        v_dados.NNUMEMCON            := reg.NNUMEMCON;
        v_dados.NNUMEMMCON           := reg.NNUMEMMCON;
        v_dados.NFACACPRE            := reg.NFACACPRE;
        v_dados.NLOCAPRES            := reg.NLOCAPRES;
        v_dados.CCATELOTE            := reg.CCATELOTE;
        v_dados.NNUMEPACOT           := reg.NNUMEPACOT;
        v_dados.CTPMNCPRE            := reg.CTPMNCPRE;
        v_dados.NORIGCPRE            := reg.norigcpre;
        v_dados.POOL_DE_RISCO        := FUN_CONTRATO_POOL_DE_RISCO(v_NNUMETITU,reg.DATA_LANCAMENTO);
        v_modalidade_prestador       := fun_modalidade_prestador(reg.nnumecont, reg.rede, v_cbenetitu);
        if v_Modalidade_Prestador in ('H','1') then
          v_dados.TIPO_CONTAPRESTADOR := '1';  -- Habitual ou Conta contabil pre pagamento
        elsif v_Modalidade_Prestador = '5' then
          v_dados.TIPO_CONTAPRESTADOR := '2';  --Conta de prestação de serviço (Reversão da PEL/ANS)
        elsif v_Modalidade_Prestador = '2' then
          v_dados.TIPO_CONTAPRESTADOR := '15'; --Conta contabil pos pagamento
        end if;
        pipe row (v_dados);
      end if;
    end loop;

    --Faço essa verificação para conferir se ira existir algum caso que deva ser consultado no SQL abaixo.
    select nvl(count(1),0) into v_nnumetitu_cont
      from hsslote, hsscont
     where hsslote.dcomplote > p_DataInicio
       and hsslote.dcomplote < p_DataFim +1
       and hsslote.nnumelote = hsscont.nnumelote
       and hsscont.nnumetitu is not null;

    if v_nnumetitu_cont > 0 then
      --Contas com o "NNUMETITU" preenchido
      for reg in (select ccomplote, dcomplote, cdesclote,
                       decode(ccomplote,to_char(drecelote,'MM/YYYY'),drecelote,last_day(to_date('01/'||ccomplote,'DD/MM/YYYY'))) data_lancamento,
                       decode(ctipopmed,'<',ec.hospitalar,
                                        '>',ec.hospitalar,
                                        '=',ec.hospitalar,
                                        ec.honorarios) honorarios,
                       case
                         when ec.credepres = 'T' then
                           'W'
                         when ec.cambucont in ('A','1','2','3','4','5','6') then
                           decode(case
                                    when v_dsip_conf is null or v_dsip_conf > to_date('01/'||ccomplote,'DD/MM/YYYY') then
                                      csip_cont
                                    else
                                      decode(ctipopmed,'<',csip_cont,'>',csip_cont,'=',csip_cont,ctipopmed)
                                    end,
                                            'C','1',
                                            'N','2','H','2','R','2','O','2','BB','2','CU','2','CM','2','CD','2',
                                            'HG','2','CL','2','ET','2','SO','2','UT','2','UI','2','US','2','UM','2',
                                            'K','3','V','3','X','3','Y','3','*','3','Z','3','J','3',
                                            '&','3','$','3','U','3','B','3','%','3','@','3','#','3','E','3','º','3',
                                            'M','4','L','4','Q','4','G','4','P','4','S','4','HA','4','HC','4','ID','4','TA','4',
                                            'F','5','T','5','[','5',
                                            'D','Z',
                                            'A','6','<','6','>','6','=','6','I','6','SF','6','SA','6','SN','6','ST','6','SP','6',
                                            '1','F','2','G','ER','G','3','H','4','I','5','J','6','K',
                                            '7','L','RS','L','RD','L','9','M','8','N','AE','N','PO','N','PU','N')
                         when ec.cambucont = 'I' then
                           decode(ctipopmed,'C','7','I','7','A','7','CB','7','FF','7','IC','7','IM','7','LT','7','RA','7','VA','7',
                                            'N','8','H','8','R','8','O','8',
                                            'K','8','V','8','X','8','Y','8',
                                            '*','8','Z','8','J','8','&','8','$','8','º','8',
                                            'U','8','B','8','%','8','@','8',
                                            '#','8','E','8',
                                            'M','9','L','9','Q','9','G','9',
                                            'P','9','S','9','F','9','T','9',
                                            '[','9',
                                            '<','0',
                                            '2','G',
                                            '>','X',
                                            '=','T','D','Y')
                       end tipo_despesa,
                       ec.nnumeconge, ec.nnumeestab, ec.cctb_conge,
                       ec.nnumecont, ec.nnumepcon, ec.nnumetaxa, dcriacont, ccortcont, datencont, daltacont, ec.cambucont, ec.csip_cont,
                       ec.nnumepres,ec.cnomepres,ec.cpesspres, ec.catenpres, ec.ccodipres, ec.ccredpres,
                       retorna_nota_prestador(ec.nnumelote,ec.nnumepres) nota_prestador,nprotlote,nnumelote, dprevlote, ctpaglote, ec.ctipopmed,
                       cdespcont,
                       decode(ec.cgpaglote,'R','R',ec.credepres) rede, ec.ccgc_pres,
                       ec.nnumetitu_cont,ec.cgpaglote,
                       tipo,drecelote, ec.cgruppres,ccodipmed,cnomepmed,ctipocont, ec.nnumeglosa,
                       ec.cglosalote, ec.nnumeclcon,
                       case
                       when v_catocconf = '1' then
                         case
                         when ec.catoicpre is not null then  -- Quando vem indicado no PTU A500 o ato deve ser usado o mesmo apontado pela origem. Campo 31 do A504 - CD_ATO
                           ec.catoicpre
                         when ec.ccredpres in ('O','B','M') or ec.credepres in ('I','P','H')  then --Cooperados, Intercâmbio, Habitual ou Rede Própria
                           Case when ec.ato in ('P','1','2','3','4','A','I') then --Tudo relacionado a procedimento. Não dá para separar o custo porque existem casos onde se paga honorario e se cobra custo e vice versa
                             '1'
                           else
                             '2'
                           end
                         when ec.credenciamento_solicitante in ('O','B','M') or ec.rede_solicitante in ('I','P','H')  then -- O solicitante é Cooperados, Intercâmbio, Habitual ou Rede Própria
                             '2'
                         else
                           '7'
                         end
                       when v_catocconf = '3' then
                         case
                         when ec.catoicpre is not null then  -- Quando vem indicado no PTU A500 o ato deve ser usado o mesmo apontado pela origem. Campo 31 do A504 - CD_ATO
                           ec.catoicpre
                         when ec.credepres = 'P' and substr(somente_numeros_string(ec.ccgc_pres),1,8) <> substr(cnpj_operadora(),1,8) then --Rede Própria, mas diferente cnpj
                           '2'
                         when ec.ccredpres in ('O','B','M') or ec.credepres in ('I','P','H')  then --Cooperados, Intercâmbio, Habitual ou Rede Própria
                           '1'
                         when ec.ccredpres = 'S' and ec.cgruppres <> 'M'  then
                           '2' -- O solicitante é Cooperados, Intercâmbio, Habitual ou Rede Própria e o executante é um credenciado não médico (Psicologo,fonoaudiologo, etc..)
                         else
                           '7'
                         end
                       when v_catocconf = '4' then
                         case
                         when ec.ccredpres in ('O','B','M') or ec.credepres in ('I','P','H')  then --Cooperados, Intercâmbio, Habitual ou Rede Própria
                           '1'
                         when ec.credenciamento_solicitante in ('O','B','M') or ec.rede_solicitante in ('I','P','H')  then -- O solicitante é Cooperados, Intercâmbio, Habitual ou Rede Própria
                           '2'
                         else
                           '7'
                         end
                       else
                         case
                         when ec.catoicpre is not null then  -- Quando vem indicado no PTU A500 o ato deve ser usado o mesmo apontado pela origem. Campo 31 do A504 - CD_ATO
                           ec.catoicpre
                         when ec.ccredpres in ('O','B','M') or (ec.credepres = 'P') then --Cooperados ou Rede Própria
                           '1'
                         when ec.credepres in ('I','H') then --Intercâmbio ou Habitual
                           v_cctbatointer
                         when (ec.credenciamento_solicitante in ('O','B','M') or ec.rede_solicitante in ('I','P','H')) and ec.ccredpres = 'S' and ec.cgruppres <> 'M'  then
                           '2' -- O solicitante é Cooperados, Intercâmbio, Habitual ou Rede Própria e o executante é um credenciado não médico (Psicologo,fonoaudiologo, etc..)
                         else
                           '7'
                         end
                       end Ato_Cooperativo, ec.ato,
                       ec.nnumecppre, ec.nnumeclapr, ec.nnumeppre, ec.dpagappre, ec.demisppre, ec.nnumecpre,
                       ec.cprovlote, ec.nnumetcon, ec.nnumemcon, ec.nnumemmcon, ec.nnumeusua, ec.nfacacpre, ec.nlocapres, ec.ccatelote, ec.nnumepacot, ec.ctpmncpre, ec.norigcpre,
                       ec.nnumea550r
                    from table (PKG_REG_AUXILIARES.eventos_conhecidos(p_DataInicio,p_DataFim,p_IdConta,p_Quadro)) ec
                   where ec.nnumetitu_cont is not null) loop

        if (p_quadro is null) or ((p_quadro is not null) and (reg.cctb_conge = 'S')) then
          if reg.nnumea550r is not null then
            vDataComp := reg.datencont;
          else
            vDataComp := reg.dcomplote;
          end if;

          open cr_DadosUsuarios(reg.nnumeusua,reg.cdespcont,vDataComp,reg.nlocapres,reg.nnumecont);
          fetch cr_DadosUsuarios into v_nnumeusua,v_ccodiusua,v_cnomeusua,v_c_cpfusua,v_ntituusua,
                                      v_cans_usua,v_cdespcont,v_ndia_venci,v_nnumeestab,v_nnumepsaud,
                                      v_cbenetitu,v_nnumeconge,v_ccodititu,v_nnumetitu,v_cans_titu,
                                      v_cnatutitu,v_nnumeplan,v_beneficiario,v_ccodiplan,v_cans_plan,
                                      v_ccobeplan,v_clei_plan,v_cmodaplan,v_crazaempr,v_c_cgcempr;
          close cr_DadosUsuarios;

          v_dados.CCOMPLOTE            := reg.CCOMPLOTE;
          v_dados.DCOMPLOTE            := reg.DCOMPLOTE;
          v_dados.CDESCLOTE            := reg.CDESCLOTE;
          v_dados.DATA_LANCAMENTO      := reg.DATA_LANCAMENTO;
          v_dados.HONORARIOS           := reg.HONORARIOS;
          v_dados.TIPO_DESPESA         := reg.TIPO_DESPESA;
          v_dados.BENEFICIARIO         := v_BENEFICIARIO;
          v_dados.MODALIDADE           := v_CMODAPLAN;
          v_dados.LEI                  := v_CLEI_PLAN;
          v_dados.NATUREZA             := v_CNATUTITU;
          v_dados.COBERTURA            := v_CCOBEPLAN;
          v_dados.NNUMECONGE           := reg.NNUMECONGE;
          v_dados.NNUMEESTAB           := reg.NNUMEESTAB;
          v_dados.CCTB_CONGE           := reg.CCTB_CONGE;
          v_dados.CCODIPLAN            := v_CCODIPLAN;
          v_dados.CANS_PLAN            := v_CANS_PLAN;
          v_dados.CANS_USUA            := v_CANS_USUA;
          v_dados.CANS_TITU            := v_CANS_TITU;
          v_dados.NNUMECONT            := reg.NNUMECONT;
          v_dados.NNUMEPCON            := reg.NNUMEPCON;
          v_dados.NNUMETAXA            := reg.NNUMETAXA;
          v_dados.DCRIACONT            := reg.DCRIACONT;
          v_dados.CCORTCONT            := reg.CCORTCONT;
          v_dados.DATENCONT            := reg.DATENCONT;
          v_dados.DALTACONT            := reg.DALTACONT;
          v_dados.CAMBUCONT            := reg.CAMBUCONT;
          v_dados.CSIP_CONT            := reg.CSIP_CONT;
          v_dados.NNUMEPRES            := reg.NNUMEPRES;
          v_dados.CNOMEPRES            := reg.CNOMEPRES;
          v_dados.CPESSPRES            := reg.CPESSPRES;
          v_dados.CATENPRES            := reg.CATENPRES;
          v_dados.CCODIPRES            := reg.CCODIPRES;
          v_dados.CCREDPRES            := reg.CCREDPRES;
          v_dados.NOTA_PRESTADOR       := reg.NOTA_PRESTADOR;
          v_dados.NPROTLOTE            := reg.NPROTLOTE;
          v_dados.NNUMELOTE            := reg.NNUMELOTE;
          v_dados.DPREVLOTE            := reg.DPREVLOTE;
          v_dados.CTPAGLOTE            := reg.CTPAGLOTE;
          v_dados.CTIPOPMED            := reg.CTIPOPMED;
          v_dados.CDESPCONT            := v_CDESPCONT;
          v_dados.REDE                 := reg.REDE;
          v_dados.CCGC_PRES            := reg.CCGC_PRES;
          v_dados.CCODITITU            := v_CCODITITU;
          v_dados.NNUMETITU            := v_NNUMETITU;
          v_dados.CNOMEUSUA            := v_CNOMEUSUA;
          v_dados.C_CPFUSUA            := v_C_CPFUSUA;
          v_dados.NTITUUSUA            := v_NTITUUSUA;
          v_dados.NNUMEUSUA            := v_NNUMEUSUA;
          v_dados.CCODIUSUA            := v_CCODIUSUA;
          v_dados.CRAZAEMPR            := v_CRAZAEMPR;
          v_dados.C_CGCEMPR            := v_C_CGCEMPR;
          v_dados.NNUMETITU_CONT       := reg.NNUMETITU_CONT;
          v_dados.CGPAGLOTE            := reg.CGPAGLOTE;
          v_dados.TIPO                 := reg.TIPO;
          v_dados.DRECELOTE            := reg.DRECELOTE;
          v_dados.CGRUPPRES            := reg.CGRUPPRES;
          v_dados.NDIA_VENCI           := v_NDIA_VENCI;
          v_dados.CCODIPMED            := reg.CCODIPMED;
          v_dados.CNOMEPMED            := reg.CNOMEPMED;
          v_dados.CTIPOCONT            := reg.CTIPOCONT;
          v_dados.NNUMEGLOSA           := reg.NNUMEGLOSA;
          v_dados.CGLOSALOTE           := reg.CGLOSALOTE;
          v_dados.CONGENERE_TITU       := v_NNUMECONGE;
          v_dados.NNUMECLCON           := reg.NNUMECLCON;
          v_dados.CBENETITU            := v_CBENETITU;
          v_dados.ATO_COOPERATIVO      := reg.ATO_COOPERATIVO;
          v_dados.ATO                  := reg.ATO;
          v_dados.NNUMECPPRE           := reg.NNUMECPPRE;
          v_dados.NNUMECLAPR           := reg.NNUMECLAPR;
          v_dados.NNUMEPPRE            := reg.NNUMEPPRE;
          v_dados.DPAGAPPRE            := reg.DPAGAPPRE;
          v_dados.DEMISPPRE            := reg.DEMISPPRE;
          v_dados.NNUMECPRE            := reg.NNUMECPRE;
          v_dados.NNUMEPSAUD           := v_NNUMEPSAUD;
          v_dados.ESTAB_TITU           := v_NNUMEESTAB;
          v_dados.NNUMEPLAN            := v_NNUMEPLAN;
          v_dados.CPROVLOTE            := reg.CPROVLOTE;
          v_dados.NNUMETCON            := reg.NNUMETCON;
          v_dados.NNUMEMCON            := reg.NNUMEMCON;
          v_dados.NNUMEMMCON           := reg.NNUMEMMCON;
          v_dados.NFACACPRE            := reg.NFACACPRE;
          v_dados.NLOCAPRES            := reg.NLOCAPRES;
          v_dados.CCATELOTE            := reg.CCATELOTE;
          v_dados.NNUMEPACOT           := reg.NNUMEPACOT;
          v_dados.CTPMNCPRE            := reg.CTPMNCPRE;
          v_dados.NORIGCPRE            := reg.norigcpre;
          v_dados.POOL_DE_RISCO        := FUN_CONTRATO_POOL_DE_RISCO(v_NNUMETITU,reg.DATA_LANCAMENTO);
          v_modalidade_prestador       := fun_modalidade_prestador(reg.nnumecont, reg.rede, v_cbenetitu);
          if v_Modalidade_Prestador in ('H','1') then
            v_dados.TIPO_CONTAPRESTADOR := '1';  -- Habitual ou Conta contabil pre pagamento
          elsif v_Modalidade_Prestador = '5' then
            v_dados.TIPO_CONTAPRESTADOR := '2';  --Conta de prestação de serviço (Reversão da PEL/ANS)
          elsif v_Modalidade_Prestador = '2' then
            v_dados.TIPO_CONTAPRESTADOR := '15'; --Conta contabil pos pagamento
          end if;
          pipe row (v_dados);
        end if;
      end loop;
    end if;
  end ctb_ec_2009;

  function eventos_glosados (p_DataInicio in Date default null, p_DataFim in Date default null, p_IdConta in number default null, p_Quadro in varchar2 default null) return typ_tb_eventos_glosados pipelined as
    v_dados     typ_eventos_glosados;
    v_habitual  varchar2(1);
  begin
    for contas in (select hsscont.nnumecont,hsscont.nnumeusua,hsscont.datencont,hsscont.nlocapres, hsslote.dcomplote
                     from hsscont, hsslote
                    where p_Quadro is null
                      and p_IdConta is not null
                      and hsscont.nnumecont = p_IdConta
                      and hsscont.nnumelote = hsslote.nnumelote
                      and hsslote.cglosalote in ('1','6','7')
                   union all
                   select hsscont.nnumecont,hsscont.nnumeusua,hsscont.datencont,hsscont.nlocapres, hsslote.dcomplote
                     from hsscont, hsslote
                    where p_Quadro = '1'
                      and ((hsscont.nnumecont = p_IdConta) or (p_IdConta is null))
                      and hsscont.nnumelote = hsslote.nnumelote
                      and hsslote.cglosalote in ('1','6','7')
                      and hsslote.dcomplote >= p_DataInicio
                      and hsslote.dcomplote < p_DataFim +1) loop

      v_habitual := beneficiario.fun_usuario_habitual(contas.nnumeusua, contas.dcomplote, contas.nlocapres);

      for reg in (select hssglosa.nnumeglosa,hssglosa.nnumetcon,hssglosa.nnumemcon,hssglosa.nnumemmcon,hssglosa.nnumetaxa,
                         decode(hssglosa.citemglosa,'D','=','T','=','>') ctipopmed, -- se for taxa, fica como taxa o restante contabiliza como medicamento
                         hssglosa.citemglosa, hssglosa.nvaloglosa total,
                         case
                           when hssglosa.nnumepcon  is not null then 1
                           when hssglosa.nnumetcon  is not null then 2
                           when hssglosa.nnumemcon  is not null then 3
                           when hssglosa.nnumemmcon is not null then 14
                           when hssglosa.nnumepcon is null and hssglosa.nnumetcon is null and hssglosa.nnumemcon is null and hssglosa.nnumemcon is null then 4
                         end tipo,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres, finpres.ccgc_pres,
                         finpres.nnumepres, finpres.nnumeclapr, finpres.ccodipres,
                         finpres.cpesspres, finpres.cnomepres,  finpres.cgruppres,
                         finpres.catenpres, finpres.cfconpres,  finpres.ccredpres,
                         substr(integra_ctb_plano.fun_retorna_ato(catocconf,null,finpres.ccredpres,finpres.credepres,hssglosa.citemglosa,solicitante.ccredpres,solicitante.ccredpres,finpres.ccgc_pres,finpres.cgruppres,'S'),1,1) Ato_Cooperativo,
                         hsscont.nnumecont, hsscont.nnumeusua, hsscont.nnumetitu nnumetitu_cont,
                         hsscont.dcriacont, hsscont.ccortcont, hsscont.datencont, hsscont.daltacont,
                         hsscont.cambucont, hsscont.csip_cont, hsscont.cdespcont, hsscont.ctipocont,
                         hsscont.nnumeclcon,
                         hsslote.nnumeconge, hsslote.nnumeestab, hsslote.dprevlote, hsslote.ctpaglote,
                         hsslote.ccomplote,  hsslote.dcomplote,  hsslote.cdesclote, hsslote.drecelote,
                         hsslote.nnumelote,  hsslote.nprotlote,  hsslote.cnotalote, hsslote.cgpaglote,
                         nvl(hsslote.cglosalote,'1') cglosalote, hsslote.cprovlote, hsslote.nclotlotec,
                         to_number(nvl(to_char(hsslote.drecelote,'DD'),'01')) dia,
                         nvl(cctb_conge,'S') cctb_conge,
                         'O' tipo_glosa, --outras
                         to_number(null) nnumepcon, to_char(null) ccodipmed,to_char(null) cnomepmed,
                         solicitante.cgruppres grupo_solicitante,solicitante.ccredpres rede_solicitante, solicitante.ccredpres credenciamento_solicitante,
                         to_number(null) nnumecpre, to_number(null) nnumeppre, hsscont.nlocapres, hsslote.ccatelote, retorna_id_pctcm_glosa(hssglosa.nnumeglosa) id_pacote, to_char(null) ctpmncpre
                    from hssglosa,finpres,hsscont,hsslote,finpres solicitante,hssconf,hssconge
                   where hssglosa.nnumecont = contas.nnumecont
                     and hssglosa.nnumepcon is null
                     and hssglosa.nnumepres = finpres.nnumepres
                     and finpres.catenpres is not null
                     and hssglosa.nnumecont = hsscont.nnumecont
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.cglosalote in ('1','6','7')
                     and hsslote.nnumeconge = hssconge.nnumeconge(+)
                     and hsscont.nsolipres = solicitante.nnumepres(+)) loop

        v_dados.NNUMECONT                 := reg.NNUMECONT;
        v_dados.NNUMECONGE                := reg.NNUMECONGE;
        v_dados.NNUMEUSUA                 := reg.NNUMEUSUA;
        v_dados.NNUMETITU_CONT            := reg.NNUMETITU_CONT;
        v_dados.NNUMEESTAB                := reg.NNUMEESTAB;
        v_dados.CREDEPRES                 := reg.CREDEPRES;
        v_dados.CCGC_PRES                 := reg.CCGC_PRES;
        v_dados.DCRIACONT                 := reg.DCRIACONT;
        v_dados.CCORTCONT                 := reg.CCORTCONT;
        v_dados.DATENCONT                 := reg.DATENCONT;
        v_dados.DALTACONT                 := reg.DALTACONT;
        v_dados.DPREVLOTE                 := reg.DPREVLOTE;
        v_dados.NNUMEPRES                 := reg.NNUMEPRES;
        v_dados.CTPAGLOTE                 := reg.CTPAGLOTE;
        v_dados.CTIPOPMED                 := reg.CTIPOPMED;
        v_dados.CCOMPLOTE                 := reg.CCOMPLOTE;
        v_dados.DCOMPLOTE                 := reg.DCOMPLOTE;
        v_dados.CDESCLOTE                 := reg.CDESCLOTE;
        v_dados.DRECELOTE                 := reg.DRECELOTE;
        v_dados.CGLOSALOTE                := reg.CGLOSALOTE;
        v_dados.CPROVLOTE                 := reg.CPROVLOTE;
        v_dados.DIA                       := reg.DIA;
        v_dados.TIPO_GLOSA                := reg.TIPO_GLOSA;
        v_dados.CPESSPRES                 := reg.CPESSPRES;
        v_dados.CNOMEPRES                 := reg.CNOMEPRES;
        v_dados.NNUMELOTE                 := reg.NNUMELOTE;
        v_dados.NPROTLOTE                 := reg.NPROTLOTE;
        v_dados.CAMBUCONT                 := reg.CAMBUCONT;
        v_dados.CSIP_CONT                 := reg.CSIP_CONT;
        v_dados.CNOTALOTE                 := reg.CNOTALOTE;
        v_dados.CDESPCONT                 := reg.CDESPCONT;
        v_dados.CGPAGLOTE                 := reg.CGPAGLOTE;
        v_dados.NNUMEGLOSA                := reg.NNUMEGLOSA;
        v_dados.TOTAL                     := reg.TOTAL;
        v_dados.CGRUPPRES                 := reg.CGRUPPRES;
        v_dados.CATENPRES                 := reg.CATENPRES;
        v_dados.CFCONPRES                 := reg.CFCONPRES;
        v_dados.NNUMEPCON                 := reg.NNUMEPCON;
        v_dados.CCODIPMED                 := reg.CCODIPMED;
        v_dados.CNOMEPMED                 := reg.CNOMEPMED;
        v_dados.CTIPOCONT                 := reg.CTIPOCONT;
        v_dados.NNUMECLCON                := reg.NNUMECLCON;
        v_dados.CCREDPRES                 := reg.CCREDPRES;
        v_dados.CITEMGLOSA                := reg.CITEMGLOSA;
        v_dados.GRUPO_SOLICITANTE         := reg.GRUPO_SOLICITANTE;
        v_dados.REDE_SOLICITANTE          := reg.REDE_SOLICITANTE;
        v_dados.CREDENCIAMENTO_SOLICITANTE:= reg.CREDENCIAMENTO_SOLICITANTE;
        v_dados.ATO_COOPERATIVO           := reg.ATO_COOPERATIVO;
        v_dados.CCTB_CONGE                := reg.CCTB_CONGE;
        v_dados.NCLOTLOTEC                := reg.NCLOTLOTEC;
        v_dados.NNUMETAXA                 := reg.NNUMETAXA;
        v_dados.NNUMECPRE                 := reg.NNUMECPRE;
        v_dados.NNUMEPPRE                 := reg.NNUMEPPRE;
        v_dados.TIPO                      := reg.TIPO;
        v_dados.NNUMETCON                 := reg.NNUMETCON;
        v_dados.NNUMEMCON                 := reg.NNUMEMCON;
        v_dados.NNUMEMMCON                := reg.NNUMEMMCON;
        v_dados.NLOCAPRES                 := reg.NLOCAPRES;
        v_dados.CCATELOTE                 := reg.CCATELOTE;
        v_dados.ID_PACOTE                 := reg.ID_PACOTE;
        v_dados.CTPMNCPRE                 := reg.CTPMNCPRE;
        pipe row (v_dados);
      end loop;

      -- Glosa de Procedimentos
      for reg in (select hssglosa.nnumeglosa,hssglosa.nnumetcon,hssglosa.nnumemcon,hssglosa.nnumemmcon, to_number(null) nnumetaxa,
                         hsspmed.ctipopmed,
                         hssglosa.citemglosa, hssglosa.nvaloglosa total,
                         case
                           when hssglosa.nnumepcon  is not null then 1
                           when hssglosa.nnumetcon  is not null then 2
                           when hssglosa.nnumemcon  is not null then 3
                           when hssglosa.nnumemmcon is not null then 14
                           when hssglosa.nnumepcon is null and hssglosa.nnumetcon is null and hssglosa.nnumemcon is null and hssglosa.nnumemcon is null then 4
                         end tipo,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres, finpres.ccgc_pres,
                         finpres.nnumepres,finpres.nnumeclapr,finpres.ccodipres,
                         finpres.cpesspres,finpres.cnomepres,finpres.cgruppres,
                         finpres.catenpres, finpres.cfconpres,finpres.ccredpres,
                         substr(integra_ctb_plano.fun_retorna_ato(catocconf,null,finpres.ccredpres,finpres.credepres,hssglosa.citemglosa,solicitante.ccredpres,solicitante.ccredpres,finpres.ccgc_pres,finpres.cgruppres,'S'),1,1) Ato_Cooperativo,
                         hsspcon.nnumecont, hsscont.nnumeusua, hsscont.nnumetitu nnumetitu_cont,
                         hsscont.dcriacont, hsscont.ccortcont, hsscont.datencont, hsscont.daltacont,
                         hsscont.cambucont, hsscont.csip_cont, hsscont.cdespcont, hsscont.ctipocont,
                         hsscont.nnumeclcon,
                         hsslote.nnumeconge, hsslote.nnumeestab, hsslote.dprevlote, hsslote.ctpaglote,
                         hsslote.ccomplote,  hsslote.dcomplote,  hsslote.cdesclote, hsslote.drecelote,
                         hsslote.nnumelote,  hsslote.nprotlote,  hsslote.cnotalote, hsslote.cgpaglote,
                         nvl(hsslote.cglosalote,'1') cglosalote, hsslote.cprovlote, hsslote.nclotlotec,
                         to_number(nvl(to_char(hsslote.drecelote,'DD'),'01')) dia,
                         nvl(cctb_conge,'S') cctb_conge,
                         'P' tipo_glosa, -- Procedimentos
                         hsspcon.nnumepcon, hsspcon.ccodipmed, hsspmed.cnomepmed,
                         solicitante.cgruppres grupo_solicitante,solicitante.credepres rede_solicitante, solicitante.ccredpres credenciamento_solicitante,
                         to_number(null) nnumecpre,to_number(null) nnumeppre, hsscont.nlocapres, hsslote.ccatelote,retorna_id_pctcm_glosa(hssglosa.nnumeglosa) id_pacote, to_char(null) ctpmncpre
                    from hssglosa,finpres,hsspcon,hsspmed,hsscont,hsslote,finpres solicitante,hssconf,hssconge
                   where hssglosa.nnumecont = contas.nnumecont
                     and hssglosa.nnumepres = finpres.nnumepres
                     and finpres.catenpres is not null
                     and hssglosa.nnumepcon = hsspcon.nnumepcon
                     and hsspcon.ccodipmed = hsspmed.ccodipmed
                     and hsspcon.nnumecont = hsscont.nnumecont
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.cglosalote in ('1','6','7')
                     and hsslote.nnumeconge = hssconge.nnumeconge(+)
                     and hsscont.nsolipres = solicitante.nnumepres(+)) loop

        v_dados.NNUMECONT                 := reg.NNUMECONT;
        v_dados.NNUMECONGE                := reg.NNUMECONGE;
        v_dados.NNUMEUSUA                 := reg.NNUMEUSUA;
        v_dados.NNUMETITU_CONT            := reg.NNUMETITU_CONT;
        v_dados.NNUMEESTAB                := reg.NNUMEESTAB;
        v_dados.CREDEPRES                 := reg.CREDEPRES;
        v_dados.CCGC_PRES                 := reg.CCGC_PRES;
        v_dados.DCRIACONT                 := reg.DCRIACONT;
        v_dados.CCORTCONT                 := reg.CCORTCONT;
        v_dados.DATENCONT                 := reg.DATENCONT;
        v_dados.DALTACONT                 := reg.DALTACONT;
        v_dados.DPREVLOTE                 := reg.DPREVLOTE;
        v_dados.NNUMEPRES                 := reg.NNUMEPRES;
        v_dados.CTPAGLOTE                 := reg.CTPAGLOTE;
        v_dados.CTIPOPMED                 := reg.CTIPOPMED;
        v_dados.CCOMPLOTE                 := reg.CCOMPLOTE;
        v_dados.DCOMPLOTE                 := reg.DCOMPLOTE;
        v_dados.CDESCLOTE                 := reg.CDESCLOTE;
        v_dados.DRECELOTE                 := reg.DRECELOTE;
        v_dados.CGLOSALOTE                := reg.CGLOSALOTE;
        v_dados.CPROVLOTE                 := reg.CPROVLOTE;
        v_dados.DIA                       := reg.DIA;
        v_dados.TIPO_GLOSA                := reg.TIPO_GLOSA;
        v_dados.CPESSPRES                 := reg.CPESSPRES;
        v_dados.CNOMEPRES                 := reg.CNOMEPRES;
        v_dados.NNUMELOTE                 := reg.NNUMELOTE;
        v_dados.NPROTLOTE                 := reg.NPROTLOTE;
        v_dados.CAMBUCONT                 := reg.CAMBUCONT;
        v_dados.CSIP_CONT                 := reg.CSIP_CONT;
        v_dados.CNOTALOTE                 := reg.CNOTALOTE;
        v_dados.CDESPCONT                 := reg.CDESPCONT;
        v_dados.CGPAGLOTE                 := reg.CGPAGLOTE;
        v_dados.NNUMEGLOSA                := reg.NNUMEGLOSA;
        v_dados.TOTAL                     := reg.TOTAL;
        v_dados.CGRUPPRES                 := reg.CGRUPPRES;
        v_dados.CATENPRES                 := reg.CATENPRES;
        v_dados.CFCONPRES                 := reg.CFCONPRES;
        v_dados.NNUMEPCON                 := reg.NNUMEPCON;
        v_dados.CCODIPMED                 := reg.CCODIPMED;
        v_dados.CNOMEPMED                 := reg.CNOMEPMED;
        v_dados.CTIPOCONT                 := reg.CTIPOCONT;
        v_dados.NNUMECLCON                := reg.NNUMECLCON;
        v_dados.CCREDPRES                 := reg.CCREDPRES;
        v_dados.CITEMGLOSA                := reg.CITEMGLOSA;
        v_dados.GRUPO_SOLICITANTE         := reg.GRUPO_SOLICITANTE;
        v_dados.REDE_SOLICITANTE          := reg.REDE_SOLICITANTE;
        v_dados.CREDENCIAMENTO_SOLICITANTE:= reg.CREDENCIAMENTO_SOLICITANTE;
        v_dados.ATO_COOPERATIVO           := reg.ATO_COOPERATIVO;
        v_dados.CCTB_CONGE                := reg.CCTB_CONGE;
        v_dados.NCLOTLOTEC                := reg.NCLOTLOTEC;
        v_dados.NNUMETAXA                 := reg.NNUMETAXA;
        v_dados.NNUMECPRE                 := reg.NNUMECPRE;
        v_dados.NNUMEPPRE                 := reg.NNUMEPPRE;
        v_dados.TIPO                      := reg.TIPO;
        v_dados.NNUMETCON                 := reg.NNUMETCON;
        v_dados.NNUMEMCON                 := reg.NNUMEMCON;
        v_dados.NNUMEMMCON                := reg.NNUMEMMCON;
        v_dados.NLOCAPRES                 := reg.NLOCAPRES;
        v_dados.CCATELOTE                 := reg.CCATELOTE;
        v_dados.ID_PACOTE                 := reg.ID_PACOTE;
        v_dados.CTPMNCPRE                 := reg.CTPMNCPRE;
        pipe row (v_dados);
      end loop;
    end loop;

    for contas in (select hsscont.nnumecont, to_number(null) id_fincpre_origem, hsscont.nnumeusua, hsscont.nlocapres, hsslote.dcomplote
                     from hsscont, hsslote
                    where p_Quadro is null
                      and p_IdConta is not null
                      and hsscont.nnumecont = p_IdConta
                      and hsscont.nnumelote = hsslote.nnumelote
                      and hsslote.cglosalote not in ('1','6','7','5')
                   union
                   select hsscont.nnumecont, to_number(null) id_fincpre_origem, hsscont.nnumeusua, hsscont.nlocapres, hsslote.dcomplote
                     from hsscont, hsslote
                    where p_Quadro = '1'
                      and ((hsscont.nnumecont = p_IdConta) or (p_IdConta is null))
                      and hsscont.nnumelote = hsslote.nnumelote
                      and hsslote.cglosalote not in ('1','6','7','5')
                      and hsslote.dcomplote >= p_DataInicio
                      and hsslote.dcomplote < p_DataFim +1
                   union
                   select distinct fincpre.nnumecont, to_number(null) id_fincpre_origem, hsscont.nnumeusua, hsscont.nlocapres, hsslote.dcomplote
                     from fincpre, hsslote, hsscont
                    where p_Quadro = '1'
                      and ((fincpre.nnumecont = p_IdConta) or (p_IdConta is null))
                      and fincpre.ngloslote =  hsslote.nnumelote
                      and fincpre.nnumelote <> hsslote.nnumelote
                      and fincpre.nnumecont = hsscont.nnumecont(+)
                      and hsslote.cglosalote = '5'
                      and hsslote.dcomplote >= p_DataInicio
                      and hsslote.dcomplote < p_DataFim +1
                    union
                   select distinct origem.nnumecont, origem.nnumecpre id_fincpre_origem, hsscont.nnumeusua, hsscont.nlocapres, hsslote.dcomplote
                     from fincpre origem,fincpre destino,finadpre,finppre,fineven,finconf, hsscont, hsslote
                    where p_Quadro = '1'
                      and ((origem.nnumecont = p_IdConta) or (p_IdConta is null))
                      and origem.nnumecpre = finadpre.norigcpre
                      and origem.nnumecont = hsscont.nnumecont(+)
                      and origem.nnumelote = hsslote.nnumelote(+)
                      and finadpre.nnumeadpre = destino.nnumeadpre
                      and destino.nnumeppre = finppre.nnumeppre
                      and decode(nvl(cdctbeven,ccevpconf),'E',finppre.demisppre,'U',Last_Day(finppre.demisppre),finppre.dpagappre) >= p_DataInicio
                      and decode(nvl(cdctbeven,ccevpconf),'E',finppre.demisppre,'U',Last_Day(finppre.demisppre),finppre.dpagappre) < p_DataFim +1
                      and destino.nnumeeven = fineven.nnumeeven
                      and cdc__even = 'D') loop

      v_habitual := beneficiario.fun_usuario_habitual(contas.nnumeusua, contas.dcomplote, contas.nlocapres);

      -- Glosas Descontadas no Pagamento
      for reg in (select hssglosa.nnumeglosa,hssglosa.nnumetcon, hssglosa.nnumemcon,hssglosa.nnumemmcon,hssglosa.nnumetaxa,
                         decode(hssglosa.citemglosa,'D','=','T','=','>') ctipopmed, -- se for taxa, fica como taxa o restante contabiliza como medicamento
                         hssglosa.citemglosa,fincpre.nvalocpre total,
                         case
                           when hssglosa.nnumepcon  is not null then 1
                           when hssglosa.nnumetcon  is not null then 2
                           when hssglosa.nnumemcon  is not null then 3
                           when hssglosa.nnumemmcon is not null then 14
                           when hssglosa.nnumepcon is null and hssglosa.nnumetcon is null and hssglosa.nnumemcon is null and hssglosa.nnumemcon is null then 4
                         end tipo,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres, finpres.ccgc_pres,
                         finpres.nnumepres, finpres.nnumeclapr,finpres.ccodipres,
                         finpres.cpesspres, finpres.cnomepres, finpres.cgruppres,
                         finpres.catenpres, finpres.cfconpres, finpres.ccredpres,
                         substr(integra_ctb_plano.fun_retorna_ato(catocconf,fincpre.catoicpre,finpres.ccredpres,finpres.credepres,hssglosa.citemglosa,solicitante.ccredpres,solicitante.ccredpres,finpres.ccgc_pres,finpres.cgruppres,'S'),1,1) Ato_Cooperativo,
                         hsscont.nnumecont,hsscont.nnumeusua,hsscont.nnumetitu nnumetitu_cont,
                         hsscont.dcriacont,hsscont.ccortcont,hsscont.datencont, hsscont.daltacont,
                         hsscont.cambucont,hsscont.csip_cont,hsscont.cdespcont, hsscont.ctipocont,
                         hsscont.nnumeclcon,
                         hsslote.nnumeconge,hsslote.nnumeestab,hsslote.dprevlote,hsslote.ctpaglote,
                         hsslote.ccomplote, hsslote.dcomplote, hsslote.cdesclote,hsslote.drecelote,
                         hsslote.nnumelote, hsslote.nprotlote, hsslote.cnotalote,hsslote.cgpaglote,
                         nvl(hsslote.cglosalote,'1') cglosalote, hsslote.cprovlote, hsslote.nclotlotec,
                         to_number(nvl(to_char(drecelote,'DD'),'01')) dia,
                         nvl(cctb_conge,'S') cctb_conge,
                         'O' tipo_glosa, --outras
                         hssglosa.nnumepcon, fincpre.ccodipmed, to_char(null) cnomepmed,
                         solicitante.cgruppres grupo_solicitante,solicitante.ccredpres rede_solicitante, solicitante.ccredpres credenciamento_solicitante,
                         fincpre.nnumecpre, fincpre.nnumeppre, hsscont.nlocapres, hsslote.ccatelote, retorna_id_pctcm_glosa(hssglosa.nnumeglosa) id_pacote, fincpre.ctpmncpre
                    from hssglosa,fincpre,fineven,finppre,finpres,hsscont,hsslote,finpres solicitante,hssconf,hssconge
                   where hssglosa.nnumecont = contas.nnumecont
                     and contas.id_fincpre_origem is null
                     and hssglosa.nnumeglosa = fincpre.nnumeglosa
                     and hssglosa.nnumepcon is null
                     and fincpre.nnumeeven = fineven.nnumeeven
                     and fineven.cdc__even = 'D'
                     and fincpre.nnumeppre = finppre.nnumeppre
                     and finppre.nnumepres = finpres.nnumepres
                     and finpres.catenpres is not null
                     and hssglosa.nnumecont = hsscont.nnumecont
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.cglosalote not in ('1','6','7')
                     and hsslote.nnumeconge = hssconge.nnumeconge(+)
                     and hsscont.nsolipres = solicitante.nnumepres(+)
                   union all
                  select to_number(null) nnumeglosa,origem.nnumetcon, origem.nnumemcon,origem.nnumemmcon,origem.nnumetaxa,
                         decode(origem.cato_cpre,'D','=','T','=','>') ctipopmed, -- se for taxa, fica como taxa o restante contabiliza como medicamento
                         origem.cato_cpre,destino.nvalocpre total,
                         case
                           when origem.nnumepcon  is not null then 1
                           when origem.nnumetcon  is not null then 2
                           when origem.nnumemcon  is not null then 3
                           when origem.nnumemmcon is not null then 14
                           when origem.nnumepcon is null and origem.nnumetcon is null and origem.nnumemcon is null and origem.nnumemcon is null then 4
                         end tipo,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres, finpres.ccgc_pres,
                         finpres.nnumepres, finpres.nnumeclapr,finpres.ccodipres,
                         finpres.cpesspres, finpres.cnomepres, finpres.cgruppres,
                         finpres.catenpres, finpres.cfconpres, finpres.ccredpres,
                         substr(integra_ctb_plano.fun_retorna_ato(catocconf,origem.catoicpre,finpres.ccredpres,finpres.credepres,origem.cato_cpre,solicitante.ccredpres,solicitante.ccredpres,finpres.ccgc_pres,finpres.cgruppres,'S'),1,1) Ato_Cooperativo,
                         hsscont.nnumecont,hsscont.nnumeusua,hsscont.nnumetitu nnumetitu_cont,
                         hsscont.dcriacont,hsscont.ccortcont,hsscont.datencont, hsscont.daltacont,
                         hsscont.cambucont,hsscont.csip_cont,hsscont.cdespcont, hsscont.ctipocont,
                         hsscont.nnumeclcon,
                         hsslote.nnumeconge,hsslote.nnumeestab,finppre.dpagappre dprevlote,hsslote.ctpaglote,
                         to_char(decode(nvl(cdctbeven,ccevpconf),'E',finppre.demisppre,'U',Last_Day(finppre.demisppre),finppre.dpagappre),'mm/yyyy') ccomplote,
                         decode(nvl(cdctbeven,ccevpconf),'E',finppre.demisppre,'U',Last_Day(finppre.demisppre),finppre.dpagappre) dcomplote,
                         hsslote.cdesclote,finppre.demisppre drecelote, hsslote.nnumelote, hsslote.nprotlote, hsslote.cnotalote,hsslote.cgpaglote,
                         nvl(hsslote.cglosalote,'1') cglosalote, hsslote.cprovlote, hsslote.nclotlotec,
                         to_number(nvl(to_char(finppre.demisppre,'DD'),'01')) dia,
                         nvl(cctb_conge,'S') cctb_conge,
                         'O' tipo_glosa, --outras
                         origem.nnumepcon, origem.ccodipmed, to_char(null) cnomepmed,
                         solicitante.cgruppres grupo_solicitante,solicitante.ccredpres rede_solicitante, solicitante.ccredpres credenciamento_solicitante,
                         origem.nnumecpre, destino.nnumeppre, hsscont.nlocapres, hsslote.ccatelote, origem.nnumepctcm id_pacote, origem.ctpmncpre
                    from fincpre origem, fincpre destino, finadpre, fineven,finppre,finpres,hsscont,hsslote,finpres solicitante,hssconf,hssconge,finconf
                   where origem.nnumecont = contas.nnumecont
                     and origem.nnumecpre = contas.id_fincpre_origem
                     and origem.nnumecpre = finadpre.norigcpre
                     and origem.nnumepcon is null
                     and finadpre.nnumeadpre = destino.nnumeadpre
                     and destino.nnumeeven = fineven.nnumeeven
                     and fineven.cdc__even = 'D'
                     and destino.nnumeppre = finppre.nnumeppre
                     and finppre.nnumepres = finpres.nnumepres
                     and finpres.catenpres is not null
                     and origem.nnumecont = hsscont.nnumecont
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.nnumeconge = hssconge.nnumeconge(+)
                     and hsscont.nsolipres = solicitante.nnumepres(+)) loop

        v_dados.NNUMECONT                 := reg.NNUMECONT;
        v_dados.NNUMECONGE                := reg.NNUMECONGE;
        v_dados.NNUMEUSUA                 := reg.NNUMEUSUA;
        v_dados.NNUMETITU_CONT            := reg.NNUMETITU_CONT;
        v_dados.NNUMEESTAB                := reg.NNUMEESTAB;
        v_dados.CREDEPRES                 := reg.CREDEPRES;
        v_dados.CCGC_PRES                 := reg.CCGC_PRES;
        v_dados.DCRIACONT                 := reg.DCRIACONT;
        v_dados.CCORTCONT                 := reg.CCORTCONT;
        v_dados.DATENCONT                 := reg.DATENCONT;
        v_dados.DALTACONT                 := reg.DALTACONT;
        v_dados.DPREVLOTE                 := reg.DPREVLOTE;
        v_dados.NNUMEPRES                 := reg.NNUMEPRES;
        v_dados.CTPAGLOTE                 := reg.CTPAGLOTE;
        v_dados.CTIPOPMED                 := reg.CTIPOPMED;
        v_dados.CCOMPLOTE                 := reg.CCOMPLOTE;
        v_dados.DCOMPLOTE                 := reg.DCOMPLOTE;
        v_dados.CDESCLOTE                 := reg.CDESCLOTE;
        v_dados.DRECELOTE                 := reg.DRECELOTE;
        v_dados.CGLOSALOTE                := reg.CGLOSALOTE;
        v_dados.CPROVLOTE                 := reg.CPROVLOTE;
        v_dados.DIA                       := reg.DIA;
        v_dados.TIPO_GLOSA                := reg.TIPO_GLOSA;
        v_dados.CPESSPRES                 := reg.CPESSPRES;
        v_dados.CNOMEPRES                 := reg.CNOMEPRES;
        v_dados.NNUMELOTE                 := reg.NNUMELOTE;
        v_dados.NPROTLOTE                 := reg.NPROTLOTE;
        v_dados.CAMBUCONT                 := reg.CAMBUCONT;
        v_dados.CSIP_CONT                 := reg.CSIP_CONT;
        v_dados.CNOTALOTE                 := reg.CNOTALOTE;
        v_dados.CDESPCONT                 := reg.CDESPCONT;
        v_dados.CGPAGLOTE                 := reg.CGPAGLOTE;
        v_dados.NNUMEGLOSA                := reg.NNUMEGLOSA;
        v_dados.TOTAL                     := reg.TOTAL;
        v_dados.CGRUPPRES                 := reg.CGRUPPRES;
        v_dados.CATENPRES                 := reg.CATENPRES;
        v_dados.CFCONPRES                 := reg.CFCONPRES;
        v_dados.NNUMEPCON                 := reg.NNUMEPCON;
        v_dados.CCODIPMED                 := reg.CCODIPMED;
        v_dados.CNOMEPMED                 := reg.CNOMEPMED;
        v_dados.CTIPOCONT                 := reg.CTIPOCONT;
        v_dados.NNUMECLCON                := reg.NNUMECLCON;
        v_dados.CCREDPRES                 := reg.CCREDPRES;
        v_dados.CITEMGLOSA                := reg.CITEMGLOSA;
        v_dados.GRUPO_SOLICITANTE         := reg.GRUPO_SOLICITANTE;
        v_dados.REDE_SOLICITANTE          := reg.REDE_SOLICITANTE;
        v_dados.CREDENCIAMENTO_SOLICITANTE:= reg.CREDENCIAMENTO_SOLICITANTE;
        v_dados.ATO_COOPERATIVO           := reg.ATO_COOPERATIVO;
        v_dados.CCTB_CONGE                := reg.CCTB_CONGE;
        v_dados.NCLOTLOTEC                := reg.NCLOTLOTEC;
        v_dados.NNUMETAXA                 := reg.NNUMETAXA;
        v_dados.NNUMECPRE                 := reg.NNUMECPRE;
        v_dados.NNUMEPPRE                 := reg.NNUMEPPRE;
        v_dados.TIPO                      := reg.TIPO;
        v_dados.NNUMETCON                 := reg.NNUMETCON;
        v_dados.NNUMEMCON                 := reg.NNUMEMCON;
        v_dados.NNUMEMMCON                := reg.NNUMEMMCON;
        v_dados.NLOCAPRES                 := reg.NLOCAPRES;
        v_dados.CCATELOTE                 := reg.CCATELOTE;
        v_dados.ID_PACOTE                 := reg.ID_PACOTE;
        v_dados.CTPMNCPRE                 := reg.CTPMNCPRE;
        v_dados.NORIGCPRE                 := contas.id_fincpre_origem;
        pipe row (v_dados);
      end loop;

      -- Glosas de Procedimentos Descontadas no Pagamento
      for reg in (select hssglosa.nnumeglosa,hssglosa.nnumetcon,hssglosa.nnumemcon,hssglosa.nnumemmcon,hssglosa.nnumetaxa,
                         hsspmed.ctipopmed,
                         hssglosa.citemglosa,fincpre.nvalocpre total,
                         case
                           when hssglosa.nnumepcon  is not null then 1
                           when hssglosa.nnumetcon  is not null then 2
                           when hssglosa.nnumemcon  is not null then 3
                           when hssglosa.nnumemmcon is not null then 14
                           when hssglosa.nnumepcon is null and hssglosa.nnumetcon is null and hssglosa.nnumemcon is null and hssglosa.nnumemcon is null then 4
                         end tipo,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres, finpres.ccgc_pres,
                         finpres.nnumepres,finpres.nnumeclapr, finpres.ccodipres,
                         finpres.cpesspres,finpres.cnomepres,  finpres.cgruppres,
                         finpres.catenpres,finpres.cfconpres,  finpres.ccredpres,
                         substr(integra_ctb_plano.fun_retorna_ato(catocconf,fincpre.catoicpre,finpres.ccredpres,finpres.credepres,hssglosa.citemglosa,solicitante.ccredpres,solicitante.ccredpres,finpres.ccgc_pres,finpres.cgruppres,'S'),1,1) Ato_Cooperativo,
                         hsscont.nnumecont,hsscont.nnumeusua,hsscont.nnumetitu nnumetitu_cont,
                         hsscont.dcriacont,hsscont.ccortcont,hsscont.datencont,hsscont.daltacont,
                         hsscont.cambucont,hsscont.csip_cont,hsscont.cdespcont, hsscont.ctipocont,
                         hsscont.nnumeclcon,
                         hsslote.nnumeconge,hsslote.nnumeestab,hsslote.dprevlote,hsslote.ctpaglote,
                         hsslote.ccomplote,hsslote.dcomplote,hsslote.cdesclote,hsslote.drecelote,
                         hsslote.nnumelote,hsslote.nprotlote,hsslote.cnotalote,hsslote.cgpaglote,
                         nvl(cglosalote,'1') cglosalote, hsslote.cprovlote,hsslote.nclotlotec,
                         to_number(nvl(to_char(hsslote.drecelote,'DD'),'01')) dia,
                         nvl(cctb_conge,'S') cctb_conge,
                         'O' tipo_glosa, --outras
                         hssglosa.nnumepcon, fincpre.ccodipmed, to_char(null) cnomepmed,
                         solicitante.cgruppres grupo_solicitante,solicitante.ccredpres rede_solicitante, solicitante.ccredpres credenciamento_solicitante,
                         fincpre.nnumecpre, fincpre.nnumeppre, hsscont.nlocapres, hsslote.ccatelote, retorna_id_pctcm_glosa(hssglosa.nnumeglosa) id_pacote, fincpre.ctpmncpre
                    from hssglosa,fincpre,fineven,finppre,finpres,hsspcon,hsspmed,hsscont,hsslote,finpres solicitante,hssconf,hssconge
                   where hssglosa.nnumecont = contas.nnumecont
                     and contas.id_fincpre_origem is null
                     and hssglosa.nnumeglosa = fincpre.nnumeglosa
                     and fincpre.nnumeeven = fineven.nnumeeven
                     and fineven.cdc__even = 'D'
                     and fincpre.nnumeppre = finppre.nnumeppre
                     and finppre.nnumepres = finpres.nnumepres
                     and finpres.catenpres is not null
                     and hssglosa.nnumepcon = hsspcon.nnumepcon
                     and hsspcon.ccodipmed = hsspmed.ccodipmed
                     and hsspcon.nnumecont = hsscont.nnumecont
                     and hssglosa.nnumecont = hsscont.nnumecont
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.cglosalote not in ('1','6','7')
                     and hsslote.nnumeconge = hssconge.nnumeconge(+)
                     and hsscont.nsolipres = solicitante.nnumepres(+)
                   union all
                  select to_number(null) nnumeglosa,origem.nnumetcon,origem.nnumemcon,origem.nnumemmcon,origem.nnumetaxa,
                         hsspmed.ctipopmed,
                         origem.cato_cpre citemglosa,destino.nvalocpre total,
                         case
                           when origem.nnumepcon  is not null then 1
                           when origem.nnumetcon  is not null then 2
                           when origem.nnumemcon  is not null then 3
                           when origem.nnumemmcon is not null then 14
                           when origem.nnumepcon is null and origem.nnumetcon is null and origem.nnumemcon is null and origem.nnumemcon is null then 4
                         end tipo,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres, finpres.ccgc_pres,
                         finpres.nnumepres,finpres.nnumeclapr, finpres.ccodipres,
                         finpres.cpesspres,finpres.cnomepres,  finpres.cgruppres,
                         finpres.catenpres,finpres.cfconpres,  finpres.ccredpres,
                         substr(integra_ctb_plano.fun_retorna_ato(catocconf,origem.catoicpre,finpres.ccredpres,finpres.credepres,origem.cato_cpre,solicitante.ccredpres,solicitante.ccredpres,finpres.ccgc_pres,finpres.cgruppres,'S'),1,1) Ato_Cooperativo,
                         hsscont.nnumecont,hsscont.nnumeusua,hsscont.nnumetitu nnumetitu_cont,
                         hsscont.dcriacont,hsscont.ccortcont,hsscont.datencont,hsscont.daltacont,
                         hsscont.cambucont,hsscont.csip_cont,hsscont.cdespcont, hsscont.ctipocont,
                         hsscont.nnumeclcon,
                         hsslote.nnumeconge,hsslote.nnumeestab,finppre.dpagappre dprevlote,hsslote.ctpaglote,
                         to_char(decode(nvl(cdctbeven,ccevpconf),'E',finppre.demisppre,'U',Last_Day(finppre.demisppre),finppre.dpagappre),'mm/yyyy') ccomplote,
                         decode(nvl(cdctbeven,ccevpconf),'E',finppre.demisppre,'U',Last_Day(finppre.demisppre),finppre.dpagappre) dcomplote,hsslote.cdesclote,finppre.demisppre drecelote,
                         hsslote.nnumelote,hsslote.nprotlote,hsslote.cnotalote,hsslote.cgpaglote,
                         nvl(cglosalote,'1') cglosalote, hsslote.cprovlote,hsslote.nclotlotec,
                         to_number(nvl(to_char(finppre.demisppre,'DD'),'01')) dia,
                         nvl(cctb_conge,'S') cctb_conge,
                         'O' tipo_glosa, --outras
                         origem.nnumepcon, origem.ccodipmed, to_char(null) cnomepmed,
                         solicitante.cgruppres grupo_solicitante,solicitante.ccredpres rede_solicitante, solicitante.ccredpres credenciamento_solicitante,
                         origem.nnumecpre, destino.nnumeppre, hsscont.nlocapres, hsslote.ccatelote, origem.nnumepctcm id_pacote, origem.ctpmncpre
                    from fincpre origem,fincpre destino,finadpre,fineven,finppre,finpres,hsspcon,hsspmed,hsscont,hsslote,finpres solicitante,hssconf,hssconge,finconf
                   where origem.nnumecont = contas.nnumecont
                     and origem.nnumecpre = contas.id_fincpre_origem
                     and origem.nnumecpre = finadpre.norigcpre
                     and finadpre.nnumeadpre = destino.nnumeadpre
                     and destino.nnumeppre = finppre.nnumeppre
                     and finppre.nnumepres = finpres.nnumepres
                     and finpres.catenpres is not null
                     and destino.nnumeeven = fineven.nnumeeven
                     and fineven.cdc__even = 'D'
                     and origem.nnumepcon = hsspcon.nnumepcon
                     and hsspcon.ccodipmed = hsspmed.ccodipmed
                     and hsspcon.nnumecont = hsscont.nnumecont
                     and origem.nnumecont = hsscont.nnumecont
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.nnumeconge = hssconge.nnumeconge(+)
                     and hsscont.nsolipres = solicitante.nnumepres(+)) loop

        v_dados.NNUMECONT                 := reg.NNUMECONT;
        v_dados.NNUMECONGE                := reg.NNUMECONGE;
        v_dados.NNUMEUSUA                 := reg.NNUMEUSUA;
        v_dados.NNUMETITU_CONT            := reg.NNUMETITU_CONT;
        v_dados.NNUMEESTAB                := reg.NNUMEESTAB;
        v_dados.CREDEPRES                 := reg.CREDEPRES;
        v_dados.CCGC_PRES                 := reg.CCGC_PRES;
        v_dados.DCRIACONT                 := reg.DCRIACONT;
        v_dados.CCORTCONT                 := reg.CCORTCONT;
        v_dados.DATENCONT                 := reg.DATENCONT;
        v_dados.DALTACONT                 := reg.DALTACONT;
        v_dados.DPREVLOTE                 := reg.DPREVLOTE;
        v_dados.NNUMEPRES                 := reg.NNUMEPRES;
        v_dados.CTPAGLOTE                 := reg.CTPAGLOTE;
        v_dados.CTIPOPMED                 := reg.CTIPOPMED;
        v_dados.CCOMPLOTE                 := reg.CCOMPLOTE;
        v_dados.DCOMPLOTE                 := reg.DCOMPLOTE;
        v_dados.CDESCLOTE                 := reg.CDESCLOTE;
        v_dados.DRECELOTE                 := reg.DRECELOTE;
        v_dados.CGLOSALOTE                := reg.CGLOSALOTE;
        v_dados.CPROVLOTE                 := reg.CPROVLOTE;
        v_dados.DIA                       := reg.DIA;
        v_dados.TIPO_GLOSA                := reg.TIPO_GLOSA;
        v_dados.CPESSPRES                 := reg.CPESSPRES;
        v_dados.CNOMEPRES                 := reg.CNOMEPRES;
        v_dados.NNUMELOTE                 := reg.NNUMELOTE;
        v_dados.NPROTLOTE                 := reg.NPROTLOTE;
        v_dados.CAMBUCONT                 := reg.CAMBUCONT;
        v_dados.CSIP_CONT                 := reg.CSIP_CONT;
        v_dados.CNOTALOTE                 := reg.CNOTALOTE;
        v_dados.CDESPCONT                 := reg.CDESPCONT;
        v_dados.CGPAGLOTE                 := reg.CGPAGLOTE;
        v_dados.NNUMEGLOSA                := reg.NNUMEGLOSA;
        v_dados.TOTAL                     := reg.TOTAL;
        v_dados.CGRUPPRES                 := reg.CGRUPPRES;
        v_dados.CATENPRES                 := reg.CATENPRES;
        v_dados.CFCONPRES                 := reg.CFCONPRES;
        v_dados.NNUMEPCON                 := reg.NNUMEPCON;
        v_dados.CCODIPMED                 := reg.CCODIPMED;
        v_dados.CNOMEPMED                 := reg.CNOMEPMED;
        v_dados.CTIPOCONT                 := reg.CTIPOCONT;
        v_dados.NNUMECLCON                := reg.NNUMECLCON;
        v_dados.CCREDPRES                 := reg.CCREDPRES;
        v_dados.CITEMGLOSA                := reg.CITEMGLOSA;
        v_dados.GRUPO_SOLICITANTE         := reg.GRUPO_SOLICITANTE;
        v_dados.REDE_SOLICITANTE          := reg.REDE_SOLICITANTE;
        v_dados.CREDENCIAMENTO_SOLICITANTE:= reg.CREDENCIAMENTO_SOLICITANTE;
        v_dados.ATO_COOPERATIVO           := reg.ATO_COOPERATIVO;
        v_dados.CCTB_CONGE                := reg.CCTB_CONGE;
        v_dados.NCLOTLOTEC                := reg.NCLOTLOTEC;
        v_dados.NNUMETAXA                 := reg.NNUMETAXA;
        v_dados.NNUMECPRE                 := reg.NNUMECPRE;
        v_dados.NNUMEPPRE                 := reg.NNUMEPPRE;
        v_dados.TIPO                      := reg.TIPO;
        v_dados.NNUMETCON                 := reg.NNUMETCON;
        v_dados.NNUMEMCON                 := reg.NNUMEMCON;
        v_dados.NNUMEMMCON                := reg.NNUMEMMCON;
        v_dados.NLOCAPRES                 := reg.NLOCAPRES;
        v_dados.CCATELOTE                 := reg.CCATELOTE;
        v_dados.ID_PACOTE                 := reg.ID_PACOTE;
        v_dados.CTPMNCPRE                 := reg.CTPMNCPRE;
        v_dados.NORIGCPRE                 := contas.id_fincpre_origem;
        pipe row (v_dados);
      end loop;
    end loop;

    for contas in (select hsscont.nnumecont, hsscont.nnumeusua, hsscont.nlocapres, hsslote.dcomplote
                     from hsscont, hsslote
                    where p_Quadro is null
                      and p_IdConta is not null
                      and hsscont.nnumecont = p_IdConta
                      and hsscont.nnumelote = hsslote.nnumelote
                      and hsslote.cglosalote = '4'
                      and hsslote.cgpaglote = 'R'
                   union all
                   select hsscont.nnumecont, hsscont.nnumeusua, hsscont.nlocapres, hsslote.dcomplote
                     from hsscont, hsslote
                    where p_Quadro = '0'
                      and ((hsscont.nnumecont = p_IdConta) or (p_IdConta is null))
                      and hsscont.nnumelote = hsslote.nnumelote
                      and hsslote.cglosalote = '4'
                      and hsslote.cgpaglote = 'R'
                      and hsslote.dcomplote >= p_DataInicio
                      and hsslote.dcomplote < p_DataFim +1
                   union all
                   select hsscont.nnumecont, hsscont.nnumeusua, hsscont.nlocapres, hsslote.dcomplote
                     from hsscont, hsslote
                    where p_Quadro = '1'
                      and ((hsscont.nnumecont = p_IdConta) or (p_IdConta is null))
                      and hsscont.nnumelote = hsslote.nnumelote
                      and hsslote.cglosalote = '4'
                      and hsslote.cgpaglote = 'R'
                      and hsslote.dcomplote >= p_DataInicio
                      and hsslote.dcomplote < p_DataFim +1) loop

      v_habitual := beneficiario.fun_usuario_habitual(contas.nnumeusua, contas.dcomplote, contas.nlocapres);

      -- Para Lotes de Reembolso
      for reg in (select hssglosa.nnumeglosa,hssglosa.nnumetcon, hssglosa.nnumemcon, hssglosa.nnumemmcon,hssglosa.nnumetaxa,
                         decode(hssglosa.citemglosa,'D','=','T','=','>') ctipopmed, -- se for taxa, fica como taxa o restante contabiliza como medicamento
                         hssglosa.citemglosa, hssglosa.nvaloglosa total,
                         case
                           when hssglosa.nnumepcon  is not null then 1
                           when hssglosa.nnumetcon  is not null then 2
                           when hssglosa.nnumemcon  is not null then 3
                           when hssglosa.nnumemmcon is not null then 14
                           when hssglosa.nnumepcon is null and hssglosa.nnumetcon is null and hssglosa.nnumemcon is null and hssglosa.nnumemcon is null then 4
                         end tipo,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres, finpres.ccgc_pres,
                         finpres.nnumepres, finpres.nnumeclapr,finpres.ccodipres,
                         finpres.cpesspres, finpres.cnomepres, finpres.cgruppres,
                         finpres.catenpres, finpres.cfconpres, finpres.ccredpres,
                         substr(integra_ctb_plano.fun_retorna_ato(catocconf,null,finpres.ccredpres,finpres.credepres,hssglosa.citemglosa,solicitante.ccredpres,solicitante.ccredpres,finpres.ccgc_pres,finpres.cgruppres,'S'),1,1) Ato_Cooperativo,
                         hsscont.nnumecont,hsscont.nnumeusua,hsscont.nnumetitu nnumetitu_cont,
                         hsscont.dcriacont,hsscont.ccortcont,hsscont.datencont,hsscont.daltacont,
                         hsscont.cambucont,hsscont.csip_cont,hsscont.cdespcont,hsscont.ctipocont,
                         hsscont.nnumeclcon,
                         hsslote.nnumeconge,hsslote.nnumeestab,hsslote.dprevlote,hsslote.ctpaglote,
                         hsslote.ccomplote,hsslote.dcomplote,hsslote.cdesclote,hsslote.drecelote,
                         hsslote.nnumelote,hsslote.nprotlote,hsslote.cnotalote,hsslote.cgpaglote,
                         nvl(hsslote.cglosalote,'1') cglosalote, hsslote.cprovlote,hsslote.nclotlotec,
                         to_number(nvl(to_char(hsslote.drecelote,'DD'),'01')) dia,
                         nvl(cctb_conge,'S') cctb_conge,
                         'O' tipo_glosa, --outras
                         to_number(null) nnumepcon, to_char(null) ccodipmed,to_char(null) cnomepmed,
                         solicitante.cgruppres grupo_solicitante,solicitante.ccredpres rede_solicitante,solicitante.ccredpres credenciamento_solicitante,
                         to_number(null) nnumecpre,to_number(null) nnumeppre, hsscont.nlocapres, hsslote.ccatelote, retorna_id_pctcm_glosa(hssglosa.nnumeglosa) id_pacote, to_char(null) ctpmncpre
                    from hssglosa,finpres,hsscont,hsslote,finpres solicitante,hssconf,hssconge
                   where hssglosa.nnumecont = contas.nnumecont
                     and hssglosa.nnumepres = finpres.nnumepres
                     and finpres.catenpres is not null
                     and hssglosa.nnumepcon is null
                     and hssglosa.nnumecont = hsscont.nnumecont
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.cglosalote = 4
                     and hsslote.cgpaglote = 'R'
                     and hsslote.nnumeconge = hssconge.nnumeconge(+)
                     and hsscont.nsolipres = solicitante.nnumepres(+)) loop

        v_dados.NNUMECONT                 := reg.NNUMECONT;
        v_dados.NNUMECONGE                := reg.NNUMECONGE;
        v_dados.NNUMEUSUA                 := reg.NNUMEUSUA;
        v_dados.NNUMETITU_CONT            := reg.NNUMETITU_CONT;
        v_dados.NNUMEESTAB                := reg.NNUMEESTAB;
        v_dados.CREDEPRES                 := reg.CREDEPRES;
        v_dados.CCGC_PRES                 := reg.CCGC_PRES;
        v_dados.DCRIACONT                 := reg.DCRIACONT;
        v_dados.CCORTCONT                 := reg.CCORTCONT;
        v_dados.DATENCONT                 := reg.DATENCONT;
        v_dados.DALTACONT                 := reg.DALTACONT;
        v_dados.DPREVLOTE                 := reg.DPREVLOTE;
        v_dados.NNUMEPRES                 := reg.NNUMEPRES;
        v_dados.CTPAGLOTE                 := reg.CTPAGLOTE;
        v_dados.CTIPOPMED                 := reg.CTIPOPMED;
        v_dados.CCOMPLOTE                 := reg.CCOMPLOTE;
        v_dados.DCOMPLOTE                 := reg.DCOMPLOTE;
        v_dados.CDESCLOTE                 := reg.CDESCLOTE;
        v_dados.DRECELOTE                 := reg.DRECELOTE;
        v_dados.CGLOSALOTE                := reg.CGLOSALOTE;
        v_dados.CPROVLOTE                 := reg.CPROVLOTE;
        v_dados.DIA                       := reg.DIA;
        v_dados.TIPO_GLOSA                := reg.TIPO_GLOSA;
        v_dados.CPESSPRES                 := reg.CPESSPRES;
        v_dados.CNOMEPRES                 := reg.CNOMEPRES;
        v_dados.NNUMELOTE                 := reg.NNUMELOTE;
        v_dados.NPROTLOTE                 := reg.NPROTLOTE;
        v_dados.CAMBUCONT                 := reg.CAMBUCONT;
        v_dados.CSIP_CONT                 := reg.CSIP_CONT;
        v_dados.CNOTALOTE                 := reg.CNOTALOTE;
        v_dados.CDESPCONT                 := reg.CDESPCONT;
        v_dados.CGPAGLOTE                 := reg.CGPAGLOTE;
        v_dados.NNUMEGLOSA                := reg.NNUMEGLOSA;
        v_dados.TOTAL                     := reg.TOTAL;
        v_dados.CGRUPPRES                 := reg.CGRUPPRES;
        v_dados.CATENPRES                 := reg.CATENPRES;
        v_dados.CFCONPRES                 := reg.CFCONPRES;
        v_dados.NNUMEPCON                 := reg.NNUMEPCON;
        v_dados.CCODIPMED                 := reg.CCODIPMED;
        v_dados.CNOMEPMED                 := reg.CNOMEPMED;
        v_dados.CTIPOCONT                 := reg.CTIPOCONT;
        v_dados.NNUMECLCON                := reg.NNUMECLCON;
        v_dados.CCREDPRES                 := reg.CCREDPRES;
        v_dados.CITEMGLOSA                := reg.CITEMGLOSA;
        v_dados.GRUPO_SOLICITANTE         := reg.GRUPO_SOLICITANTE;
        v_dados.REDE_SOLICITANTE          := reg.REDE_SOLICITANTE;
        v_dados.CREDENCIAMENTO_SOLICITANTE:= reg.CREDENCIAMENTO_SOLICITANTE;
        v_dados.ATO_COOPERATIVO           := reg.ATO_COOPERATIVO;
        v_dados.CCTB_CONGE                := reg.CCTB_CONGE;
        v_dados.NCLOTLOTEC                := reg.NCLOTLOTEC;
        v_dados.NNUMETAXA                 := reg.NNUMETAXA;
        v_dados.NNUMECPRE                 := reg.NNUMECPRE;
        v_dados.NNUMEPPRE                 := reg.NNUMEPPRE;
        v_dados.TIPO                      := reg.TIPO;
        v_dados.NNUMETCON                 := reg.NNUMETCON;
        v_dados.NNUMEMCON                 := reg.NNUMEMCON;
        v_dados.NNUMEMMCON                := reg.NNUMEMMCON;
        v_dados.NLOCAPRES                 := reg.NLOCAPRES;
        v_dados.CCATELOTE                 := reg.CCATELOTE;
        v_dados.ID_PACOTE                 := reg.ID_PACOTE;
        v_dados.CTPMNCPRE                 := reg.CTPMNCPRE;
        pipe row (v_dados);
      end loop;

      -- Glosa de Procedimentos para Lotes de Reembolso
      for reg in (select hssglosa.nnumeglosa,hssglosa.nnumetcon, hssglosa.nnumemcon,hssglosa.nnumemmcon,to_number(null) nnumetaxa,
                         hsspmed.ctipopmed,
                         hssglosa.citemglosa,hssglosa.nvaloglosa total,
                         case
                           when hssglosa.nnumepcon  is not null then 1
                           when hssglosa.nnumetcon  is not null then 2
                           when hssglosa.nnumemcon  is not null then 3
                           when hssglosa.nnumemmcon is not null then 14
                           when hssglosa.nnumepcon is null and hssglosa.nnumetcon is null and hssglosa.nnumemcon is null and hssglosa.nnumemcon is null then 4
                         end tipo,
                         case
                           when nvl(finpres.credepres,'C') in ('T','I') then
                             decode(v_habitual,'S','H',nvl(finpres.credepres,'C'))
                           else
                             nvl(finpres.credepres,'C')
                         end credepres, finpres.ccgc_pres,
                         finpres.nnumepres,finpres.nnumeclapr,finpres.ccodipres,
                         finpres.cpesspres,finpres.cnomepres,finpres.cgruppres,
                         finpres.catenpres, finpres.cfconpres,finpres.ccredpres,
                         substr(integra_ctb_plano.fun_retorna_ato(catocconf,null,finpres.ccredpres,finpres.credepres,hssglosa.citemglosa,solicitante.ccredpres,solicitante.ccredpres,finpres.ccgc_pres,finpres.cgruppres,'S'),1,1) Ato_Cooperativo,
                         hsspcon.nnumecont,hsscont.nnumeusua,hsscont.nnumetitu nnumetitu_cont,
                         hsscont.dcriacont,hsscont.ccortcont,hsscont.datencont,hsscont.daltacont,
                         hsscont.cambucont,hsscont.csip_cont,hsscont.cdespcont,hsscont.ctipocont,
                         hsscont.nnumeclcon,
                         hsslote.nnumeconge, hsslote.nnumeestab,hsslote.dprevlote,hsslote.ctpaglote,
                         hsslote.ccomplote,hsslote.dcomplote,hsslote.cdesclote,hsslote.drecelote,
                         hsslote.nnumelote,hsslote.nprotlote,hsslote.cnotalote,hsslote.cgpaglote,
                         nvl(hsslote.cglosalote,'1') cglosalote, hsslote.cprovlote,hsslote.nclotlotec,
                         to_number(nvl(to_char(hsslote.drecelote,'DD'),'01')) dia,
                         nvl(cctb_conge,'S') cctb_conge,
                         'P' tipo_glosa, -- Procedimentos
                         hsspcon.nnumepcon,hsspcon.ccodipmed, hsspmed.cnomepmed,
                         solicitante.cgruppres grupo_solicitante,solicitante.credepres rede_solicitante,solicitante.ccredpres credenciamento_solicitante,
                         to_number(null) nnumecpre,to_number(null) nnumeppre, hsscont.nlocapres, hsslote.ccatelote, retorna_id_pctcm_glosa(hssglosa.nnumeglosa) id_pacote, to_char(null) ctpmncpre
                    from hssglosa,finpres,hsspcon,hsspmed,hsscont,hsslote,finpres solicitante,hssconf,hssconge
                   where hssglosa.nnumecont = contas.nnumecont
                     and finpres.catenpres is not null
                     and hssglosa.nnumepres = finpres.nnumepres
                     and hssglosa.nnumepcon = hsspcon.nnumepcon
                     and hsspcon.ccodipmed = hsspmed.ccodipmed
                     and hsspcon.nnumecont = hsscont.nnumecont
                     and hsscont.nnumelote = hsslote.nnumelote
                     and hsslote.cglosalote = 4
                     and hsslote.cgpaglote = 'R'
                     and hsslote.nnumeconge = hssconge.nnumeconge(+)
                     and hsscont.nsolipres = solicitante.nnumepres(+)) loop

        v_dados.NNUMECONT                 := reg.NNUMECONT;
        v_dados.NNUMECONGE                := reg.NNUMECONGE;
        v_dados.NNUMEUSUA                 := reg.NNUMEUSUA;
        v_dados.NNUMETITU_CONT            := reg.NNUMETITU_CONT;
        v_dados.NNUMEESTAB                := reg.NNUMEESTAB;
        v_dados.CREDEPRES                 := reg.CREDEPRES;
        v_dados.CCGC_PRES                 := reg.CCGC_PRES;
        v_dados.DCRIACONT                 := reg.DCRIACONT;
        v_dados.CCORTCONT                 := reg.CCORTCONT;
        v_dados.DATENCONT                 := reg.DATENCONT;
        v_dados.DALTACONT                 := reg.DALTACONT;
        v_dados.DPREVLOTE                 := reg.DPREVLOTE;
        v_dados.NNUMEPRES                 := reg.NNUMEPRES;
        v_dados.CTPAGLOTE                 := reg.CTPAGLOTE;
        v_dados.CTIPOPMED                 := reg.CTIPOPMED;
        v_dados.CCOMPLOTE                 := reg.CCOMPLOTE;
        v_dados.DCOMPLOTE                 := reg.DCOMPLOTE;
        v_dados.CDESCLOTE                 := reg.CDESCLOTE;
        v_dados.DRECELOTE                 := reg.DRECELOTE;
        v_dados.CGLOSALOTE                := reg.CGLOSALOTE;
        v_dados.CPROVLOTE                 := reg.CPROVLOTE;
        v_dados.DIA                       := reg.DIA;
        v_dados.TIPO_GLOSA                := reg.TIPO_GLOSA;
        v_dados.CPESSPRES                 := reg.CPESSPRES;
        v_dados.CNOMEPRES                 := reg.CNOMEPRES;
        v_dados.NNUMELOTE                 := reg.NNUMELOTE;
        v_dados.NPROTLOTE                 := reg.NPROTLOTE;
        v_dados.CAMBUCONT                 := reg.CAMBUCONT;
        v_dados.CSIP_CONT                 := reg.CSIP_CONT;
        v_dados.CNOTALOTE                 := reg.CNOTALOTE;
        v_dados.CDESPCONT                 := reg.CDESPCONT;
        v_dados.CGPAGLOTE                 := reg.CGPAGLOTE;
        v_dados.NNUMEGLOSA                := reg.NNUMEGLOSA;
        v_dados.TOTAL                     := reg.TOTAL;
        v_dados.CGRUPPRES                 := reg.CGRUPPRES;
        v_dados.CATENPRES                 := reg.CATENPRES;
        v_dados.CFCONPRES                 := reg.CFCONPRES;
        v_dados.NNUMEPCON                 := reg.NNUMEPCON;
        v_dados.CCODIPMED                 := reg.CCODIPMED;
        v_dados.CNOMEPMED                 := reg.CNOMEPMED;
        v_dados.CTIPOCONT                 := reg.CTIPOCONT;
        v_dados.NNUMECLCON                := reg.NNUMECLCON;
        v_dados.CCREDPRES                 := reg.CCREDPRES;
        v_dados.CITEMGLOSA                := reg.CITEMGLOSA;
        v_dados.GRUPO_SOLICITANTE         := reg.GRUPO_SOLICITANTE;
        v_dados.REDE_SOLICITANTE          := reg.REDE_SOLICITANTE;
        v_dados.CREDENCIAMENTO_SOLICITANTE:= reg.CREDENCIAMENTO_SOLICITANTE;
        v_dados.ATO_COOPERATIVO           := reg.ATO_COOPERATIVO;
        v_dados.CCTB_CONGE                := reg.CCTB_CONGE;
        v_dados.NCLOTLOTEC                := reg.NCLOTLOTEC;
        v_dados.NNUMETAXA                 := reg.NNUMETAXA;
        v_dados.NNUMECPRE                 := reg.NNUMECPRE;
        v_dados.NNUMEPPRE                 := reg.NNUMEPPRE;
        v_dados.TIPO                      := reg.TIPO;
        v_dados.NNUMETCON                 := reg.NNUMETCON;
        v_dados.NNUMEMCON                 := reg.NNUMEMCON;
        v_dados.NNUMEMMCON                := reg.NNUMEMMCON;
        v_dados.NLOCAPRES                 := reg.NLOCAPRES;
        v_dados.CCATELOTE                 := reg.CCATELOTE;
        v_dados.ID_PACOTE                 := reg.ID_PACOTE;
        v_dados.CTPMNCPRE                 := reg.CTPMNCPRE;
        pipe row (v_dados);
      end loop;
    end loop;
  end eventos_glosados;

  function ctb_ec_glosado_2009 (p_DataInicio in Date default null, p_DataFim in Date default null, p_IdConta in number default null, p_Quadro in varchar2 default null) return typ_tb_ctb_ec_glosado_2009 pipelined as
  v_dados         typ_ctb_ec_glosado_2009;
  v_dsip_conf     date;
  v_catocconf     varchar2(1);
  v_compe_lote    date;

  cursor cr_DadosUsuarios (p_idusuaio number, p_cdespcont varchar2, p_dcomplote date, p_nlocapres number, p_idConta number) is
    select hssusua.nnumeusua, hssusua.nnumeplan, hssusua.ccodiusua, hssusua.cnomeusua, hssusua.c_cpfusua, hssusua.ntituusua, hssusua.cans_usua,
           decode(cbenetitu,'5','5',decode(hssusua.nnumeusua,null,'9',nvl(decode(p_cdespcont,'5','5','O','5','T','5','F','5'),cbenetitu))) cdespcont,
           nvl(hssusua.ndia_venci,hsstitu.ndia_venci) ndia_venci,
           hsstitu.nnumeestab,hsstitu.nnumepsaud,hsstitu.cbenetitu,hsstitu.nnumeconge,
           hsstitu.ccodititu,hsstitu.nnumetitu,hsstitu.cans_titu,
           case
            when beneficiario.fun_usuario_habitual(p_idusuaio, p_dcomplote ,p_nlocapres) = 'S' then
              substr(fun_conf_habitual (p_idConta, p_idusuaio, p_dcomplote, 'NATUREZA'),1,2)
            else
              cnatutitu
           end natureza,
           decode(cbenetitu,'1','B','2','B','3',decode(beneficiario.fun_usuario_habitual(hssusua.nnumeusua,p_dcomplote,p_nlocapres),'S','H','C'),'5','5','6','F') beneficiario,
           hssplan.cans_plan,
           case
            when beneficiario.fun_usuario_habitual(p_idusuaio, p_dcomplote ,p_nlocapres) = 'S' then
              substr(fun_conf_habitual (p_idConta, p_idusuaio, p_dcomplote, 'COBERTURA'),1,2)
            else
              ccobeplan
           end ccobeplan,
           case
            when beneficiario.fun_usuario_habitual(p_idusuaio, p_dcomplote ,p_nlocapres) = 'S' then
              substr(fun_conf_habitual (p_idConta, p_idusuaio, p_dcomplote, 'LEI'),1,2)
            else
              clei_plan
           end clei_plan,
           case
           when beneficiario.fun_usuario_habitual(p_idusuaio, p_dcomplote ,p_nlocapres) = 'S' then
             substr(fun_conf_habitual (p_idConta, p_idusuaio, p_dcomplote, 'MODALIDADE'),1,2)
           else
             cmodaplan
           end cmodaplan,
           hssempr.crazaempr,hssempr.c_cgcempr
      from hssusua, hsstitu , hssplan, hssempr
     where hssusua.nnumeusua = p_idusuaio
       and hssusua.nnumetitu = hsstitu.nnumetitu
       and hssusua.nnumeplan = hssplan.nnumeplan
       and hsstitu.nnumeempr = hssempr.nnumeempr(+);

  vDadosUsuario   cr_DadosUsuarios%rowtype;

  begin
    select dsip_conf , catocconf into v_dsip_conf, v_catocconf from hssconf;

    for reg in (select ec.ccomplote,ec.cdesclote,decode(ec.ccomplote,to_char(ec.drecelote,'MM/YYYY'),ec.drecelote,last_day(to_date('01/'||ec.ccomplote,'DD/MM/YYYY'))) data_lancamento,
                       ec.total honorarios,ec.nnumecont,ec.nnumepres,ec.cnomepres,retorna_nota_prestador(ec.nnumelote,ec.nnumepres) nota_prestador,ec.nnumelote,ec.nprotlote,ec.cglosalote, ec.cgpaglote, ec.dprevlote, ec.ctpaglote,
                       ec.cambucont, ec.csip_cont, ec.dcriacont, ec.ccortcont, ec.datencont, ec.nnumepcon, ec.ccodipmed, ec.ctipopmed, ec.nnumetaxa, ec.tipo_glosa, ec.ctipocont,
                       ec.credepres rede, ec.ccgc_pres, ec.daltacont,
                       case
                         when ec.credepres = 'T' then
                           'W'
                         when ec.cambucont in ('A','1','2','3','4','5','6') then
                           decode(case
                                    when v_dsip_conf is null or v_dsip_conf > to_date('01/'||ec.ccomplote,'DD/MM/YYYY') then
                                      csip_cont
                                    else
                                      decode(ec.ctipopmed,'<',ec.csip_cont,'>',ec.csip_cont,'=',ec.csip_cont,ec.ctipopmed)
                                    end,
                                            'C','1',
                                            'N','2','H','2','R','2','O','2','BB','2','CU','2','CM','2','CD','2',
                                            'HG','2','CL','2','ET','2','SO','2','UT','2','UI','2','US','2','UM','2',
                                            'K','3','V','3','X','3','Y','3','*','3','Z','3','J','3',
                                            '&','3','$','3','U','3','B','3','%','3','@','3','#','3','E','3','º','3',
                                            'M','4','L','4','Q','4','G','4','P','4','S','4','HA','4','HC','4','ID','4','TA','4',
                                            'F','5','T','5','[','5',
                                            'D','Z',
                                            'A','6','<','6','>','6','=','6','I','6','SF','6','SA','6','SN','6','ST','6','SP','6',
                                            '1','F','2','G','ER','G','3','H','4','I','5','J','6','K',
                                            '7','L','RS','L','RD','L','9','M','8','N','AE','N','PO','N','PU','N')
                         when ec.cambucont = 'I' then
                           decode(ec.ctipopmed,'C','7','I','7','A','7','CB','7','FF','7','IC','7','IM','7','LT','7','RA','7','VA','7',
                                            'N','8','H','8','R','8','O','8',
                                            'K','8','V','8','X','8','Y','8',
                                            '*','8','Z','8','J','8','&','8','$','8','º','8',
                                            'U','8','B','8','%','8','@','8',
                                            '#','8','E','8',
                                            'M','9','L','9','Q','9','G','9',
                                            'P','9','S','9','F','9','T','9',
                                            '[','9',
                                            '<','0',
                                            '>','X',
                                            '=','T','D','Y')
                       end tipo_despesa,
                       ec.nnumeestab, ec.cctb_conge,ec.nnumeusua,ec.cdespcont,
                       ec.cgruppres,ec.nnumetitu_cont, ec.nnumeglosa,drecelote,ec.cpesspres,ec.nnumeconge congenere_lote, ec.nnumeclcon,
                       ec.Ato_Cooperativo ato,ec.nclotlotec, ec.dcomplote, ec.nnumecpre, ec.nnumeppre,
                       ec.cprovlote, EC.ato_cooperativo, ec.tipo, ec.nnumetcon,ec.nnumemcon,ec.nnumemmcon, ec.nlocapres, ec.ccatelote,  ec.id_pacote, ec.ctpmncpre, ec.norigcpre
                 from table (PKG_REG_AUXILIARES.eventos_glosados(p_DataInicio, p_DataFim, p_IdConta, p_Quadro)) ec
                where ec.nnumetitu_cont is null) loop

      if (p_quadro is null) or ((p_quadro is not null) and (reg.cctb_conge = 'S')) then

        --Pego a competencia original do lote, pois o DCOMPLOTE da package, caso a conta já tenha sido cobrada inicialmente e esteja sendo glosada em outro pagamento,
        --é na verdade a data de emissão do pagamento atual.
        select hsslote.dcomplote into v_compe_lote
          from hsscont, hsslote
         where hsscont.nnumecont = reg.NNUMECONT
           and hsscont.nnumelote = hsslote.nnumelote;

        vDadosUsuario := null;
        open cr_DadosUsuarios(reg.nnumeusua,reg.cdespcont,v_compe_lote,reg.nlocapres,reg.nnumecont);
        fetch cr_DadosUsuarios into vDadosUsuario;
        close cr_DadosUsuarios;

        v_dados.CCOMPLOTE            := reg.CCOMPLOTE;
        v_dados.CDESCLOTE            := reg.CDESCLOTE;
        v_dados.DATA_LANCAMENTO      := reg.DATA_LANCAMENTO;
        v_dados.HONORARIOS           := reg.HONORARIOS;
        v_dados.NNUMECONT            := reg.NNUMECONT;
        v_dados.NNUMEPRES            := reg.NNUMEPRES;
        v_dados.CNOMEPRES            := reg.CNOMEPRES;
        v_dados.NOTA_PRESTADOR       := reg.NOTA_PRESTADOR;
        v_dados.NNUMELOTE            := reg.NNUMELOTE;
        v_dados.NPROTLOTE            := reg.NPROTLOTE;
        v_dados.CGLOSALOTE           := reg.CGLOSALOTE;
        v_dados.CGPAGLOTE            := reg.CGPAGLOTE;
        v_dados.DPREVLOTE            := reg.DPREVLOTE;
        v_dados.CTPAGLOTE            := reg.CTPAGLOTE;
        v_dados.CDESPCONT            := vDadosUsuario.CDESPCONT;
        v_dados.CAMBUCONT            := reg.CAMBUCONT;
        v_dados.CSIP_CONT            := reg.CSIP_CONT;
        v_dados.DCRIACONT            := reg.DCRIACONT;
        v_dados.DALTACONT            := reg.DALTACONT;
        v_dados.CCORTCONT            := reg.CCORTCONT;
        v_dados.DATENCONT            := reg.DATENCONT;
        v_dados.NNUMEPCON            := reg.NNUMEPCON;
        v_dados.CCODIPMED            := reg.CCODIPMED;
        v_dados.CTIPOPMED            := reg.CTIPOPMED;
        v_dados.NNUMETAXA            := reg.NNUMETAXA;
        v_dados.TIPO_GLOSA           := reg.TIPO_GLOSA;
        v_dados.CTIPOCONT            := reg.CTIPOCONT;
        v_dados.REDE                 := reg.REDE;
        v_dados.CCGC_PRES            := reg.CCGC_PRES;
        v_dados.TIPO_DESPESA         := reg.TIPO_DESPESA;
        v_dados.BENEFICIARIO         := vDadosUsuario.BENEFICIARIO;
        v_dados.MODALIDADE           := vDadosUsuario.CMODAPLAN;
        v_dados.LEI                  := vDadosUsuario.CLEI_PLAN;
        v_dados.NATUREZA             := vDadosUsuario.NATUREZA;
        v_dados.COBERTURA            := vDadosUsuario.CCOBEPLAN;
        v_dados.NNUMEESTAB           := reg.NNUMEESTAB;
        v_dados.CCTB_CONGE           := reg.CCTB_CONGE;
        v_dados.CANS_USUA            := vDadosUsuario.CANS_USUA;
        v_dados.CANS_TITU            := vDadosUsuario.CANS_TITU;
        v_dados.CANS_PLAN            := vDadosUsuario.CANS_PLAN;
        v_dados.CCODITITU            := vDadosUsuario.CCODITITU;
        v_dados.NNUMECONGE           := vDadosUsuario.NNUMECONGE;
        v_dados.NNUMETITU            := vDadosUsuario.NNUMETITU;
        v_dados.CNOMEUSUA            := vDadosUsuario.CNOMEUSUA;
        v_dados.C_CPFUSUA            := vDadosUsuario.C_CPFUSUA;
        v_dados.CCODIUSUA            := vDadosUsuario.CCODIUSUA ;
        v_dados.CGRUPPRES            := reg.CGRUPPRES;
        v_dados.CRAZAEMPR            := vDadosUsuario.CRAZAEMPR;
        v_dados.C_CGCEMPR            := vDadosUsuario.C_CGCEMPR;
        v_dados.NTITUUSUA            := vDadosUsuario.NTITUUSUA;
        v_dados.NNUMETITU_CONT       := reg.NNUMETITU_CONT;
        v_dados.NNUMEGLOSA           := reg.NNUMEGLOSA;
        v_dados.DRECELOTE            := reg.DRECELOTE;
        v_dados.NNUMEUSUA            := vDadosUsuario.NNUMEUSUA;
        v_dados.CPESSPRES            := reg.CPESSPRES;
        v_dados.NDIA_VENCI           := vDadosUsuario.NDIA_VENCI;
        v_dados.CONGENERE_LOTE       := reg.CONGENERE_LOTE;
        v_dados.NNUMECLCON           := reg.NNUMECLCON;
        v_dados.CBENETITU            := vDadosUsuario.CBENETITU;
        v_dados.ATO                  := reg.ATO;
        v_dados.NCLOTLOTEC           := reg.NCLOTLOTEC;
        v_dados.DCOMPLOTE            := reg.DCOMPLOTE;
        v_dados.NNUMEPLAN            := vDadosUsuario.NNUMEPLAN;
        v_dados.ESTAB_TITU           := vDadosUsuario.NNUMEESTAB;
        v_dados.NNUMECPRE            := reg.NNUMECPRE;
        v_dados.NNUMEPPRE            := reg.NNUMEPPRE;
        v_dados.NNUMEPSAUD           := vDadosUsuario.NNUMEPSAUD;
        v_dados.CPROVLOTE            := reg.CPROVLOTE;
        v_dados.ATO_COOPERATIVO      := reg.ATO_COOPERATIVO;
        v_dados.TIPO                 := reg.TIPO;
        v_dados.NNUMETCON            := reg.NNUMETCON;
        v_dados.NNUMEMCON            := reg.NNUMEMCON;
        v_dados.NNUMEMMCON           := reg.NNUMEMMCON;
        v_dados.NLOCAPRES            := reg.NLOCAPRES;
        v_dados.CCATELOTE            := reg.CCATELOTE;
        v_dados.ID_PACOTE            := reg.ID_PACOTE;
        v_dados.CTPMNCPRE            := reg.CTPMNCPRE;
        v_dados.NORIGCPRE            := reg.norigcpre;
        v_dados.POOL_DE_RISCO        := FUN_CONTRATO_POOL_DE_RISCO(vDadosUsuario.NNUMETITU,reg.DATA_LANCAMENTO);
        pipe row (v_dados);
      end if;
    end loop;
  end ctb_ec_glosado_2009;

  procedure stp_processa (p_DataBase    in date,
                          p_cceconf     in varchar2,
                          p_TipoPag     in varchar2,
                          p_Quadro      in varchar2) as
  begin
    PKG_REG_AUXILIARES.stp_processamento(to_date('01/01/1900','DD/MM/RRRR'),p_DataBase,p_cceconf,p_TipoPag,p_Quadro);
  end stp_processa;

  procedure stp_processa (p_DataInicio  in Date,
                          p_DataFim     in Date,
                          p_cceconf     in varchar2,
                          p_TipoPag     in varchar2,
                          p_Quadro      in varchar2) as
  begin
    PKG_REG_AUXILIARES.stp_processamento(p_DataInicio,p_DataFim,p_cceconf,p_TipoPag,p_Quadro);
  end stp_processa;

  procedure stp_processamento (p_DataInicio  in Date,
                               p_DataFim     in Date,
                               p_cceconf     in varchar2,
                               p_TipoPag     in varchar2,
                               p_Quadro      in varchar2) as
  begin
    for reg in (select *
                  from table (PKG_REG_AUXILIARES.ctb_ce_composicao(p_DataInicio,p_DataFim,p_cceconf,p_TipoPag,null,p_Quadro)))  loop

      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).NNUMEPAGA                := reg.NNUMEPAGA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).SEQUENCIA                := reg.SEQUENCIA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).ID                       := reg.ID;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).CONTABILIZA              := reg.CONTABILIZA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).DESPESA                  := reg.DESPESA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).REDE                     := reg.REDE;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).TIPO_DESPESA             := reg.TIPO_DESPESA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).CLEI_PLAN                := reg.CLEI_PLAN;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).CCOBEPLAN                := reg.CCOBEPLAN;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).CCODIPLAN                := reg.CCODIPLAN;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).CDESCPLAN                := reg.CDESCPLAN;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).NNUMETITU                := reg.NNUMETITU;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).TIPO_PESSOA              := reg.TIPO_PESSOA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).CBENETITU                := reg.CBENETITU;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).NATUREZA_BENEFICIARIO    := reg.NATUREZA_BENEFICIARIO;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).CNATUTITU                := reg.CNATUTITU;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).CMODAPLAN                := reg.CMODAPLAN;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).VALOR                    := reg.VALOR;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).DATA_INICIAL             := reg.DATA_INICIAL;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).DATA_FINAL               := reg.DATA_FINAL;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).DATA_CREDITO             := reg.DATA_CREDITO;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).ID_USUARIO               := reg.ID_USUARIO;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).ID_TITULAR               := reg.ID_TITULAR;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).NUTITUSUA                := reg.NUTITUSUA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).ID_ORIGINAL              := reg.ID_ORIGINAL;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).DESCRICAO                := reg.DESCRICAO;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).TIPO_DADO                := reg.TIPO_DADO;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).COMPETENCIA_BASE_RN314   := reg.COMPETENCIA_BASE_RN314;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).ID_GUIA                  := reg.ID_GUIA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).ID_CONTA                 := reg.ID_CONTA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).NNPARPACON               := reg.NNPARPACON;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).DATA_CONTA               := reg.DATA_CONTA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).ID_PRESTADOR             := reg.ID_PRESTADOR;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).NNUMEADPR                := reg.NNUMEADPR;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).CTRECTXMEN               := reg.CTRECTXMEN;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).NNUMEPLAN                := reg.NNUMEPLAN;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).BASE_ISS_FATURAMENTO     := reg.BASE_ISS_FATURAMENTO;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).CCTB_CONGE               := reg.CCTB_CONGE;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).CCTB_LOPG                := reg.CCTB_LOPG;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).NNUMECONT                := reg.NNUMECONT;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).CFLAGPAGA                := reg.CFLAGPAGA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).CPAGOPAGA                := reg.CPAGOPAGA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).CCOMPPAGA                := reg.CCOMPPAGA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).CSITUTITU                := reg.CSITUTITU;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).CANS_PLAN                := reg.CANS_PLAN;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).CCINTPAGA                := reg.CCINTPAGA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).CTIPODUSPG               := reg.CTIPODUSPG;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).DCANCPAGA                := reg.DCANCPAGA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).DINATPAGA                := reg.DINATPAGA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).DPARCPAGA                := reg.DPARCPAGA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).DGERAPAGA                := reg.DGERAPAGA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).DPAGAPAGA                := reg.DPAGAPAGA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).DVENCPAGA                := reg.DVENCPAGA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).DCONTTITU                := reg.DCONTTITU;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).DCREDPAGA                := reg.DCREDPAGA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).DSITUTITU                := reg.DSITUTITU;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).COMPETENCIA_BASE         := reg.COMPETENCIA_BASE;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).DINICPAGA                := reg.DINICPAGA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).DFINAPAGA                := reg.DFINAPAGA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).DVIGETITU                := reg.DVIGETITU;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).NNUMESETOR               := reg.NNUMESETOR;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).NDOCUPAGA                := reg.NDOCUPAGA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).NNUMELOPG                := reg.NNUMELOPG;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).NNUMECONGE               := reg.NNUMECONGE;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).NNUMEESTAB               := reg.NNUMEESTAB;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).NENVILOPG                := reg.NENVILOPG;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).NNUMEUSUA                := reg.NNUMEUSUA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).NNUMEEMPR                := reg.NNUMEEMPR;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).NVENCPAGA                := reg.NVENCPAGA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).NVMENPAGA                := reg.NVMENPAGA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).CANS_TITU                := reg.CANS_TITU;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).NNOTANOTAF               := reg.NNOTANOTAF;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).POOL_DE_RISCO            := reg.POOL_DE_RISCO;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).FORMA_PAGAMENTO          := reg.FORMA_PAGAMENTO;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).NNUMETITU_PAGA           := reg.NNUMETITU_PAGA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).ID_USUARIO_PAGA          := reg.ID_USUARIO_PAGA;
      AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP).TIPO_PESSOA_PAGA         := reg.TIPO_PESSOA_PAGA;
      AUX_ind_CTB_CE_COMP                                               := 1;

      if (AUX_tab_CTB_CE_COMP is not null) then
        begin

            INSERT INTO TMP_CTB_CE_COMPOSICAO_Q15 VALUES AUX_tab_CTB_CE_COMP(AUX_ind_CTB_CE_COMP);

        exception
          when others then
            RAISE_APPLICATION_ERROR(-20500,'Erro ao Inserir TMP_CTB_CE_COMPOSICAO_Q15. '||SQLERRM);
        end;

        AUX_tab_CTB_CE_COMP.DELETE;
      end if;

    end loop;

  end stp_processamento;

  procedure stp_processa2009 (p_DataInicio  in Date,
                              p_DataFim     in Date,
                              p_idConta     in number default null,
                              p_Quadro      in varchar2 default null) as
  begin
    PKG_REG_AUXILIARES.stp_processamento2009(p_DataInicio,p_DataFim,p_idConta,p_Quadro);
  end stp_processa2009;

  procedure stp_processamento2009 (p_DataInicio  in Date,
                                   p_DataFim     in Date,
                                   p_idConta     in number default null,
                                   p_Quadro in varchar2 default null) as
  begin
    --CTB_EC_2009 (Eventos Conhecidos)
    if p_quadro = '0' then
      for reg in (select *
                    from table (PKG_REG_AUXILIARES.ctb_ec_2009(p_DataInicio,p_DataFim,p_idConta,p_Quadro))) loop

        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CCOMPLOTE            := reg.CCOMPLOTE;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).DCOMPLOTE            := reg.DCOMPLOTE;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CDESCLOTE            := reg.CDESCLOTE;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).DATA_LANCAMENTO      := reg.DATA_LANCAMENTO;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).HONORARIOS           := reg.HONORARIOS;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).TIPO_DESPESA         := reg.TIPO_DESPESA;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).BENEFICIARIO         := reg.BENEFICIARIO;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).MODALIDADE           := reg.MODALIDADE;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).LEI                  := reg.LEI;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NATUREZA             := reg.NATUREZA;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).COBERTURA            := reg.COBERTURA;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NNUMECONGE           := reg.NNUMECONGE;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NNUMEESTAB           := reg.NNUMEESTAB;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CCTB_CONGE           := reg.CCTB_CONGE;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CCODIPLAN            := reg.CCODIPLAN;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CANS_PLAN            := reg.CANS_PLAN;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CANS_USUA            := reg.CANS_USUA;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CANS_TITU            := reg.CANS_TITU;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NNUMECONT            := reg.NNUMECONT;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NNUMEPCON            := reg.NNUMEPCON;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NNUMETAXA            := reg.NNUMETAXA;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).DCRIACONT            := reg.DCRIACONT;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CCORTCONT            := reg.CCORTCONT;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).DATENCONT            := reg.DATENCONT;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).DALTACONT            := reg.DALTACONT;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CAMBUCONT            := reg.CAMBUCONT;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CSIP_CONT            := reg.CSIP_CONT;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NNUMEPRES            := reg.NNUMEPRES;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CNOMEPRES            := reg.CNOMEPRES;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CPESSPRES            := reg.CPESSPRES;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CATENPRES            := reg.CATENPRES;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CCODIPRES            := reg.CCODIPRES;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CCREDPRES            := reg.CCREDPRES;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NOTA_PRESTADOR       := reg.NOTA_PRESTADOR;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NPROTLOTE            := reg.NPROTLOTE;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NNUMELOTE            := reg.NNUMELOTE;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).DPREVLOTE            := reg.DPREVLOTE;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CTPAGLOTE            := reg.CTPAGLOTE;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CTIPOPMED            := reg.CTIPOPMED;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CDESPCONT            := reg.CDESPCONT;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).REDE                 := reg.REDE;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CCGC_PRES            := reg.CCGC_PRES;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CCODITITU            := reg.CCODITITU;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NNUMETITU            := reg.NNUMETITU;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CNOMEUSUA            := reg.CNOMEUSUA;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).C_CPFUSUA            := reg.C_CPFUSUA;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NTITUUSUA            := reg.NTITUUSUA;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NNUMEUSUA            := reg.NNUMEUSUA;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CCODIUSUA            := reg.CCODIUSUA;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CRAZAEMPR            := reg.CRAZAEMPR;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).C_CGCEMPR            := reg.C_CGCEMPR;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NNUMETITU_CONT       := reg.NNUMETITU_CONT;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CGPAGLOTE            := reg.CGPAGLOTE;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).TIPO                 := reg.TIPO;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).DRECELOTE            := reg.DRECELOTE;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CGRUPPRES            := reg.CGRUPPRES;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NDIA_VENCI           := reg.NDIA_VENCI;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CCODIPMED            := reg.CCODIPMED;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CNOMEPMED            := reg.CNOMEPMED;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CTIPOCONT            := reg.CTIPOCONT;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NNUMEGLOSA           := reg.NNUMEGLOSA;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CGLOSALOTE           := reg.CGLOSALOTE;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CONGENERE_TITU       := reg.CONGENERE_TITU;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NNUMECLCON           := reg.NNUMECLCON;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CBENETITU            := reg.CBENETITU;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).ATO_COOPERATIVO      := reg.ATO_COOPERATIVO;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).ATO                  := reg.ATO;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NNUMECPPRE           := reg.NNUMECPPRE;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NNUMECLAPR           := reg.NNUMECLAPR;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NNUMEPPRE            := reg.NNUMEPPRE;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).DPAGAPPRE            := reg.DPAGAPPRE;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).DEMISPPRE            := reg.DEMISPPRE;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NNUMECPRE            := reg.NNUMECPRE;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NNUMEPSAUD           := reg.NNUMEPSAUD;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).ESTAB_TITU           := reg.ESTAB_TITU;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NNUMEPLAN            := reg.NNUMEPLAN;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CPROVLOTE            := reg.CPROVLOTE;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NNUMETCON            := reg.NNUMETCON;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NNUMEMCON            := reg.NNUMEMCON;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NNUMEMMCON           := reg.NNUMEMMCON;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NFACACPRE            := reg.NFACACPRE;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NLOCAPRES            := reg.NLOCAPRES;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CCATELOTE            := reg.CCATELOTE;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).NNUMEPACOT           := reg.NNUMEPACOT;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).CTPMNCPRE            := reg.CTPMNCPRE;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).TIPO_CONTAPRESTADOR  := reg.TIPO_CONTAPRESTADOR;
        AUX_tab_CTB_EC_2009(AUX_ind_CTB_EC_2009).POOL_DE_RISCO        := reg.POOL_DE_RISCO;
        AUX_ind_CTB_EC_2009                                           := AUX_ind_CTB_EC_2009 + 1;
      end loop;

      if (AUX_tab_CTB_EC_2009 is not null) then

        begin

          FORALL i_registro IN AUX_tab_CTB_EC_2009.FIRST..AUX_tab_CTB_EC_2009.LAST
            INSERT INTO TMP_CTB_EC_2009 VALUES AUX_tab_CTB_EC_2009(i_registro);

        exception
          when others then
            RAISE_APPLICATION_ERROR(-20500,'Erro ao Inserir TMP_CTB_EC_2009. '||SQLERRM);
        end;

        AUX_tab_CTB_EC_2009.DELETE;
        AUX_ind_CTB_EC_2009 := 1;
      end if;
    end if;

    --CTB_EC_2009_GLOSADO (Eventos Glosados)
    if p_quadro = '1' then
      for reg in (select *
                    from table (PKG_REG_AUXILIARES.ctb_ec_glosado_2009(p_DataInicio,p_DataFim,p_idConta,p_Quadro))) loop

        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CCOMPLOTE            := reg.CCOMPLOTE;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CDESCLOTE            := reg.CDESCLOTE;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).DATA_LANCAMENTO      := reg.DATA_LANCAMENTO;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).HONORARIOS           := reg.HONORARIOS;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).NNUMECONT            := reg.NNUMECONT;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).NNUMEPRES            := reg.NNUMEPRES;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CNOMEPRES            := reg.CNOMEPRES;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).NOTA_PRESTADOR       := reg.NOTA_PRESTADOR;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).NNUMELOTE            := reg.NNUMELOTE;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).NPROTLOTE            := reg.NPROTLOTE;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CGLOSALOTE           := reg.CGLOSALOTE;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CGPAGLOTE            := reg.CGPAGLOTE;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).DPREVLOTE            := reg.DPREVLOTE;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CTPAGLOTE            := reg.CTPAGLOTE;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CDESPCONT            := reg.CDESPCONT;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CAMBUCONT            := reg.CAMBUCONT;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CSIP_CONT            := reg.CSIP_CONT;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).DCRIACONT            := reg.DCRIACONT;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CCORTCONT            := reg.CCORTCONT;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).DATENCONT            := reg.DATENCONT;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).NNUMEPCON            := reg.NNUMEPCON;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CCODIPMED            := reg.CCODIPMED;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CTIPOPMED            := reg.CTIPOPMED;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).NNUMETAXA            := reg.NNUMETAXA;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).TIPO_GLOSA           := reg.TIPO_GLOSA;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CTIPOCONT            := reg.CTIPOCONT;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).REDE                 := reg.REDE;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CCGC_PRES            := reg.CCGC_PRES;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).TIPO_DESPESA         := reg.TIPO_DESPESA;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).BENEFICIARIO         := reg.BENEFICIARIO;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).MODALIDADE           := reg.MODALIDADE;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).LEI                  := reg.LEI;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).NATUREZA             := reg.NATUREZA;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).COBERTURA            := reg.COBERTURA;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).NNUMEESTAB           := reg.NNUMEESTAB;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CCTB_CONGE           := reg.CCTB_CONGE;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CANS_USUA            := reg.CANS_USUA;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CANS_TITU            := reg.CANS_TITU;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CANS_PLAN            := reg.CANS_PLAN;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CCODITITU            := reg.CCODITITU;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).NNUMECONGE           := reg.NNUMECONGE;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).NNUMETITU            := reg.NNUMETITU;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CNOMEUSUA            := reg.CNOMEUSUA;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).C_CPFUSUA            := reg.C_CPFUSUA;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CCODIUSUA            := reg.CCODIUSUA;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CGRUPPRES            := reg.CGRUPPRES;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CRAZAEMPR            := reg.CRAZAEMPR;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).C_CGCEMPR            := reg.C_CGCEMPR;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).NTITUUSUA            := reg.NTITUUSUA;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).NNUMETITU_CONT       := reg.NNUMETITU_CONT;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).NNUMEGLOSA           := reg.NNUMEGLOSA;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).DRECELOTE            := reg.DRECELOTE;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).NNUMEUSUA            := reg.NNUMEUSUA;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CPESSPRES            := reg.CPESSPRES;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).NDIA_VENCI           := reg.NDIA_VENCI;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CONGENERE_LOTE       := reg.CONGENERE_LOTE;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).NNUMECLCON           := reg.NNUMECLCON;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CBENETITU            := reg.CBENETITU;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).ATO                  := reg.ATO;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).NCLOTLOTEC           := reg.NCLOTLOTEC;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).DCOMPLOTE            := reg.DCOMPLOTE;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).NNUMEPLAN            := reg.NNUMEPLAN;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).ESTAB_TITU           := reg.ESTAB_TITU;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).NNUMECPRE            := reg.NNUMECPRE;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).NNUMEPPRE            := reg.NNUMEPPRE;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).NNUMEPSAUD           := reg.NNUMEPSAUD;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CPROVLOTE            := reg.CPROVLOTE;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).ATO_COOPERATIVO      := reg.ATO_COOPERATIVO;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).TIPO                 := reg.TIPO;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).NNUMETCON            := reg.NNUMETCON;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).NNUMEMCON            := reg.NNUMEMCON;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).NNUMEMMCON           := reg.NNUMEMMCON;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).NLOCAPRES            := reg.NLOCAPRES;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CCATELOTE            := reg.CCATELOTE;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).ID_PACOTE            := reg.ID_PACOTE;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).CTPMNCPRE            := reg.CTPMNCPRE;
        AUX_tab_CTB_EC_GLOSADO_2009(AUX_ind_CTB_EC_GLOSADO_2009).POOL_DE_RISCO        := reg.POOL_DE_RISCO;
        AUX_ind_CTB_EC_GLOSADO_2009                                                   := AUX_ind_CTB_EC_GLOSADO_2009 + 1;
      end loop;

      if (AUX_tab_CTB_EC_GLOSADO_2009 is not null) then

        begin

          FORALL i_registro IN AUX_tab_CTB_EC_GLOSADO_2009.FIRST..AUX_tab_CTB_EC_GLOSADO_2009.LAST
            INSERT INTO TMP_CTB_EC_GLOSADO_2009 VALUES AUX_tab_CTB_EC_GLOSADO_2009(i_registro);

        exception
          when others then
            RAISE_APPLICATION_ERROR(-20500,'Erro ao Inserir TMP_CTB_EC_GLOSADO_2009. '||SQLERRM);
        end;

        AUX_tab_CTB_EC_GLOSADO_2009.DELETE;
        AUX_ind_CTB_EC_GLOSADO_2009 := 1;
      end if;
    end if;
  end stp_processamento2009;

  procedure stp_exclui_processa2009(p_Quadro in varchar2) as
  begin
    if p_Quadro = '0' then
     --Apagando o quadro de eventos conhecidos
      execute immediate 'truncate table TMP_CTB_EC_2009';
    elsif p_Quadro = '1' then
     --Apagando o quadro de eventos glosados
      execute immediate 'truncate table TMP_CTB_EC_GLOSADO_2009';
    end if;
  end stp_exclui_processa2009;

  -- Processamento Livro
  procedure stp_livroimpressao   (competencia        in  varchar2,
                                  vigencia_plano     in  number,
                                  idcongenere        in  varchar2,
                                  lotes_rateio       in  varchar2,
                                  id_lote            in  number   default null,
                                  id_estabelecimento in  varchar2 default null,
                                  CompAtendimento    in  varchar2 default null,
                                  p_copart_mes       in  varchar2 default 'N',
                                  p_naoCobrado       in  varchar2 default 'N',
                                  pDataInicio        in  date     default null,
                                  pDataFinal         in  date     default null) IS

    Glosa                    number;
    RegPlan                  varchar2(30);
    CgcCpfPres               varchar2(20);
    continua_filtro          varchar2(01);
    v_id_congenere           number;
    v_mensalidade            number;
    v_cce__conf              hssconf.cce__conf%type;
    v_contacopart            number;
    v_id_pcon                number;
    v_Cpf_Cnpj_Contr         varchar2(14);
    v_Caepf_Contr            varchar2(14);
    v_recurso_glosa          varchar2(1);
    v_cidade_benef           hssusua.ccidausua%type;
    v_codigo_benef           hssusua.ccodiusua%type;
    v_nome_benef             hssusua.cnomeusua%type;
    v_tipo_despesa           varchar2(2);
    v_competencia_base_rn314 date;
    v_valor                  number;
    v_receita                ctbplano.ccodiplano%type;
    v_ccodicid_              hsscid_.ccodicid_%type;
    v_cdesccid_              hsscid_.cdesccid_%type;
    v_data                   date;
    vTotal                   number;
    vContaTaxaIntercambio    varchar2(20);
    id_abertura              number;
    v_CCOBRCONT              hsscont.ccobrcont%type;
    vDataInicio              date;
    vDataFinal               date;

    cursor cr_hsslote is
      select nnumelote id_lote, ccatelote, to_number(null) id_fincpre_origem
        from hsslote
       where ccomplote = competencia
         and (dcomplote >= vDataInicio and dcomplote <= vDataFinal)
         and nnumelote = decode(id_lote,null,nnumelote,id_lote)
         and nvl(cprovlote,'S') = 'S'
         and ccatelote = decode(CompAtendimento,null,ccatelote,CompAtendimento)
         and exists (select hsslote.nnumeestab
                       from table(explode(',',decode(id_estabelecimento,null,hsslote.nnumeestab,id_estabelecimento)))
                      where column_value = hsslote.nnumeestab
                      union all
                     select 1 from sfpestab
                      having count(*) = 0
                      union all
                     select 1 from hsslote lote
                      where lote.nnumelote = hsslote.nnumelote
                        and id_estabelecimento is null
                        and hsslote.nnumeestab is null)
       union all
      select distinct hsslote.nnumelote id_lote, hsslote.ccatelote, finadpre.norigcpre id_fincpre_origem
        from hsscont, hsslote, fincpre origem, finadpre, fincpre destino, finppre , fineven, finconf
       where decode(nvl(cdctbeven,ccevpconf),'E',finppre.demisppre,'U',Last_Day(finppre.demisppre),finppre.dpagappre) >= vDataInicio
         and decode(nvl(cdctbeven,ccevpconf),'E',finppre.demisppre,'U',Last_Day(finppre.demisppre),finppre.dpagappre) <= vDataFinal
         and id_lote is null
         and hsslote.ccatelote = decode(CompAtendimento,null,ccatelote,CompAtendimento)
         and hsscont.nnumelote = hsslote.nnumelote
         and nvl(cprovlote,'S') = 'S'
         and hsscont.nnumecont = origem.nnumecont
         and origem.nnumecpre = finadpre.norigcpre
         and finadpre.nnumeadpre = destino.nnumeadpre
         and destino.nnumeppre = finppre.nnumeppre
         and destino.nnumeeven = fineven.nnumeeven
         and exists (select hsslote.nnumeestab
                       from table(explode(',',decode(id_estabelecimento,null,hsslote.nnumeestab,id_estabelecimento)))
                      where column_value = hsslote.nnumeestab
                      union all
                     select 1 from sfpestab
                      having count(*) = 0
                      union all
                     select 1 from hsslote lote
                      where lote.nnumelote = hsslote.nnumelote
                        and id_estabelecimento is null
                        and hsslote.nnumeestab is null);

    cursor cr_temp (p_congenere in number) is
      select nnumeconge from hssconge
       where nnumeconge = p_congenere
         and exists (select * from table(explode(',',idcongenere))
                      where column_value = hssconge.nnumeconge);

    cursor cr_mensalidade_conta (p_conta number) is
      select hsspacon.nnumepaga
        from hsspacon,hsspaga
       where nnumecont = p_conta
         and hsspacon.nnumepaga = hsspaga.nnumepaga
         and decode(v_cce__conf,'8',nvl(dinicpaga,dgerapaga),'9',dgerapaga,'10',dgerapaga) >= vDataInicio
         and decode(v_cce__conf,'8',nvl(dinicpaga,dgerapaga),'9',dgerapaga,'10',dgerapaga) < vDataFinal + 1
         and hsspaga.cflagpaga <> 'P'
         and hsspaga.corigpaga <> 'D';

    cursor cr_dados_contrato(p_contrato in number) is
      select to_char(hsspsaud.nranspsaud)
        from hsspsaud,hsstitu
       where hsspsaud.nnumepsaud = hsstitu.nnumepsaud
         and hsstitu.nnumetitu = p_contrato
      union
      select fun_retorna_cnpj_cpf_contrato(nnumetitu,0,0)
        from hsstitu
       where hsstitu.nnumetitu = p_contrato
         and hsstitu.nnumepsaud is null;

    cursor cr_dados_empresa(p_nnumetitu number) is
      select nvl(hssempr.ccaepempr, hssempr.ccei_empr)
        from hsstitu,hssempr
       where hsstitu.nnumetitu = p_nnumetitu
         and hsstitu.nnumeempr = hssempr.nnumeempr;

    cursor cr_dados_titular(p_idUsuario in number) is
      select ccidaendp,ccodiusua,cnomeusua
        from (select 1,hssendp.ccidaendp,titu.ccodiusua,titu.cnomeusua
                from hssusua,hssusua titu,hssendp
               where hssusua.nnumeusua = p_idUsuario
                 and hssusua.ntituusua = titu.nnumeusua
                 and titu.nnumepess = hssendp.nnumepess
                 and hssendp.cprinendp = 'S'
               union all
              select 2,titu.ccidausua,titu.ccodiusua,titu.cnomeusua
                from hssusua,hssusua titu
               where hssusua.nnumeusua = p_idUsuario
                 and hssusua.ntituusua = titu.nnumeusua
               order by 1);

    cursor cr_verifica_copart(p_tipo number, p_nnumecont number, p_nnumepaga number, p_ctpmncpre varchar2) is
      select tipo_despesa, competencia_base_rn314, valor,
             retorna_codigo_contabil(integra_ctb_plano.conta_contabil_mensalidade(ce.cbenetitu,ce.clei_plan,ce.cmodaplan,
                                                                                  ce.cnatutitu,ce.ccobeplan,ce.rede,ce.tipo_despesa,
                                                                                  ce.nnumetitu,ce.nnumepaga,3,ce.sequencia,ce.id,
                                                                                  ce.tipo_pessoa,ce.valor,ce.despesa,hsspaga.dpagapaga,
                                                                                  ce.data_credito,to_date('01/'||Competencia,'DD/MM/YYYY'),
                                                                                  null,null,'N',ce.ato,null)) receita
        from ctb_ce_composicao ce, hsspaga
       where valor <> 0
         and decode(p_tipo,2,id_guia,id_conta)       = p_nnumecont
         and ce.nnumepaga                            = p_nnumepaga
         and decode(p_tipo,2,'O',ce.forma_pagamento) = p_ctpmncpre
         and ce.nnumepaga                            = hsspaga.nnumepaga;

    cursor cr_cid (p_nnumecont number) is
      select hsscid_.ccodicid_
        from hsscidc, hsscid_
       where hsscidc.nnumecont = p_nnumecont
         and hsscidc.nnumecid_ = hsscid_.nnumecid_;

    cursor cr_abertura (data_abertura date) is
      select nnumeaplan
        from ctbaplan
       where dvigeaplan <= data_abertura
       order by dvigeaplan desc;

    function retornaPgtoPPRE(idPpre in number) return date as
      cursor crDocu is
        select dpagadocu
          from findocu, finppre
         where finppre.nnumeppre = idPpre
           and finppre.nnumedocu = findocu.nnumedocu
           and findocu.dpagadocu is not null;

      vDocu     crDocu%rowtype;
    begin
      open crDocu;
      fetch crDocu into vDocu;
      if crDocu%found then
        return vDocu.dpagadocu;
      else
        return to_date(null);
      end if;
      close crDocu;
    end retornaPgtoPPRE;

  begin
    aux_tab_livro.delete;
    aux_ind_livro := 1;

    select hssconf.cce__conf into v_cce__conf from hssconf;
    v_recurso_glosa := nvl(Parametro_String('CTB_REC_GLOSAS'),'G');

    vDataInicio := pDataInicio;
    vDataFinal  := pDataFinal;

    if vDataInicio is null or vDataFinal is null then
      vDataInicio := to_date('01/' || competencia,'DD/MM/YYYY');
      vDataFinal  := last_day(vDataInicio);
    end if;

    for reg_cr_hsslote in cr_hsslote loop

      v_contacopart := 0;
      v_id_pcon     := 0;

      for reg in (SELECT 1 TIPOREG,
                           NNUMEUSUA  IDUSUA,
                           NNUMEPLAN  IDPLAN,
                           NNUMECONT  CONTA,
                           CTIPOCONT  TIPOCONTA,
                           DRECELOTE  DATA_AVISO,
                           TRUNC(DATA_LANCAMENTO) DATA_CONTABIL_LOTE,
                           DATENCONT  DATA_ATENDIMENTO,
                           DPAGAPPRE  DATA_VENCIMENTO,
                           NNUMEPPRE,
                           CCODIUSUA  COD_USUARIO,
                           CNOMEUSUA NOME_USUARIO,
                           C_CPFUSUA  CPF,
                           SUBSTR(GUIAS_POR_CONTA(NNUMECONT),1,30) GUIA,
                           NPROTLOTE  LOTE,
                           CCOMPLOTE  COMPETENCIA,
                           NNUMEPCON,
                           NNUMETAXA,
                           CCODIPMED PROCEDIMENTO,
                           DECODE(CTIPOPMED,'<','MATMED','>','MATMED','') MATMED,
                           DECODE(CTIPOPMED,'=','TAXA','') TAXA,
                           SUM(NFRANEVCON) TOTAL_COPARTICIPACAO,
                           SUM(NDMAIEVCON) MAIS_VALIA,
                           SUM(NDMENEVCON) MENOS_VALIA,
                           SUM(NTXADEVCON) NTXADEVCON,
                           0 VALOR_BRUTO,
                           0 GLOSA_PROCEDIMENTO,
                           0 GLOSAS_TAXA,
                           0 GLOSA_MATMED,
                           0 TOTAL_PAGO,
                           INTEGRA_CTB_PLANO.RETORNA_BENEFICIARIO(DECODE(CBENETITU,'1','B','2','B','3',DECODE(BENEFICIARIO.FUN_USUARIO_HABITUAL(NNUMEUSUA,DCOMPLOTE,NLOCAPRES),'S','H','C'),'5','5','6','F')) BENEFICIARIO,
                           INTEGRA_CTB_PLANO.RETORNA_MODALIDADE(MODALIDADE) MODALIDADE,
                           INTEGRA_CTB_PLANO.RETORNA_LEI(LEI) LEI,
                           INTEGRA_CTB_PLANO.RETORNA_NATUREZA(NATUREZA) NATUREZA,
                           INTEGRA_CTB_PLANO.RETORNA_COBERTURA(COBERTURA) COBERTURA,
                           INTEGRA_CTB_PLANO.RETORNA_REDE(DECODE(CGPAGLOTE,'R','R',REDE)) REDE,
                           INTEGRA_CTB_PLANO.RETORNA_TIPO_DESPESA(TIPO_DESPESA) TIPO_DESPESA,
                           INTEGRA_CTB_PLANO.RETORNA_ATO(ATO_COOPERATIVO) ATO,
                           SUBSTR(CDESCLOTE,1,60) COMP_CONTAB,
                           CGLOSALOTE,
                           NNUMEGLOSA,
                           NNUMEPRES IDPRES,
                           CCGC_PRES CGCPRES,
                           CNOMEPRES PRESTADOR,
                           CCODITITU CONTRATO,
                           NTITUUSUA,
                           CONGENERE_TITU,
                           NNUMEESTAB,
                           SUM(HONORARIOS*FATOR_REDE_PROPRIA(NNUMEPRES,CCOMPLOTE)) TOTAL,
                           PKG_PRESTADOR.RETORNA_CLASSIFICACAOPREST(NNUMEPRES) CLASIFICACAO,
                           INTEGRA_CTB_PLANO.RETORNA_CODIGO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO),
                                                                    MODALIDADE, REDE, LEI, NATUREZA, COBERTURA, TIPO_DESPESA,
                                                                    DECODE(CTPMNCPRE,'G','OG','J','PJ',nvl(CTPMNCPRE,'D')),
                                                                    CTIPOCONT,DATA_LANCAMENTO,ATO_COOPERATIVO) PLANO,
                           FUN_CONTRATO_POOL_DE_RISCO(NNUMETITU, DATA_LANCAMENTO) POOL_DE_RISCO, NNUMETITU, retorna_natureza_juridica(nnumetitu) natureza_jud,
                           case
                             when CTPMNCPRE = 'G' then
                               'Orçamento Global'
                             when CTPMNCPRE = 'P' then
                               'Pacote'
                             when CTPMNCPRE = 'C' then
                               'Captation'
                             else
                               ''
                           end CTPMNCPRE,
                           SUM(NVL(NDTINEVCON,0)) NDTINEVCON,
                           NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO) BENEF_CONTABIL,
                           DECODE(CTPMNCPRE,'G','OG','J','PJ',nvl(CTPMNCPRE,'D')) TIPO_CODIGO,
                           MODALIDADE MODALIDADE_SIGLA,
                           DECODE(CGPAGLOTE,'R','R',REDE) REDE_SIGLA,
                           LEI LEI_SIGLA,
                           NATUREZA NATUREZA_SIGLA,
                           COBERTURA COBERTURA_SIGLA,
                           TIPO_DESPESA TIPO_DESPESA_SIGLA,
                           ATO_COOPERATIVO ATO_SIGLA
                    FROM CTB_EC_2009
                   WHERE CCOMPLOTE = COMPETENCIA
                     AND (DCOMPLOTE >= vDataInicio and DCOMPLOTE <= vDataFinal)
                     AND ((CTIPOCONT IN ('G','A') AND (NNUMEGLOSA IS NULL OR CGLOSALOTE IN ('2','3','5','7'))) OR (CTIPOCONT <> 'G' AND CTIPOCONT <> 'A'))
                     AND NVL(CPROVLOTE,'S') = 'S' AND CCTB_CONGE = 'S'
                     AND ((CGPAGLOTE <> 'T') or (CGPAGLOTE = 'T' and lotes_rateio = 'S'))
                     AND NNUMELOTE = reg_cr_hsslote.id_lote
                     AND reg_cr_hsslote.id_fincpre_origem IS NULL
                     AND NORIGCPRE IS NULL
                   GROUP BY  NNUMEUSUA,
                             NNUMEPLAN,
                             NNUMECONT,
                             CTIPOCONT,
                             DRECELOTE,
                             TRUNC(DATA_LANCAMENTO),
                             DATENCONT,
                             DPAGAPPRE,
                             NNUMEPPRE,
                             CCODIUSUA,
                             CNOMEUSUA,
                             C_CPFUSUA,
                             SUBSTR(GUIAS_POR_CONTA(NNUMECONT),1,30),
                             NPROTLOTE,
                             CCOMPLOTE,
                             NNUMEPCON,
                             NNUMETAXA,
                             CCODIPMED,
                             DECODE(CTIPOPMED,'<','MATMED','>','MATMED',''),
                             DECODE(CTIPOPMED,'=','TAXA',''),
                             INTEGRA_CTB_PLANO.RETORNA_BENEFICIARIO(DECODE(CBENETITU,'1','B','2','B','3',DECODE(BENEFICIARIO.FUN_USUARIO_HABITUAL(NNUMEUSUA,DCOMPLOTE,NLOCAPRES),'S','H','C'),'5','5','6','F')),
                             INTEGRA_CTB_PLANO.RETORNA_MODALIDADE(MODALIDADE),
                             INTEGRA_CTB_PLANO.RETORNA_LEI(LEI),
                             INTEGRA_CTB_PLANO.RETORNA_NATUREZA(NATUREZA),
                             INTEGRA_CTB_PLANO.RETORNA_COBERTURA(COBERTURA),
                             INTEGRA_CTB_PLANO.RETORNA_REDE(DECODE(CGPAGLOTE,'R','R',REDE)),
                             INTEGRA_CTB_PLANO.RETORNA_TIPO_DESPESA(TIPO_DESPESA),
                             INTEGRA_CTB_PLANO.RETORNA_ATO(ATO_COOPERATIVO),
                             CDESCLOTE,
                             CGLOSALOTE,
                             NNUMEGLOSA,
                             NNUMEPRES,
                             CCGC_PRES,
                             CNOMEPRES,
                             CCODITITU,
                             NTITUUSUA,
                             CONGENERE_TITU,
                             NNUMEESTAB,
                             PKG_PRESTADOR.RETORNA_CLASSIFICACAOPREST(NNUMEPRES),
                             INTEGRA_CTB_PLANO.RETORNA_CODIGO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO),
                                                                      MODALIDADE, REDE, LEI, NATUREZA, COBERTURA, TIPO_DESPESA,
                                                                      DECODE(CTPMNCPRE,'G','OG','J','PJ',nvl(CTPMNCPRE,'D')),
                                                                      CTIPOCONT,DATA_LANCAMENTO,ATO_COOPERATIVO),
                             FUN_CONTRATO_POOL_DE_RISCO(NNUMETITU, DATA_LANCAMENTO), NNUMETITU, retorna_natureza_juridica(nnumetitu), CTPMNCPRE,
                             NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO),
                             DECODE(CTPMNCPRE,'G','OG','J','PJ',nvl(CTPMNCPRE,'D')),
                             MODALIDADE,
                             DECODE(CGPAGLOTE,'R','R',REDE),
                             LEI,
                             NATUREZA,
                             COBERTURA,
                             TIPO_DESPESA,
                             ATO_COOPERATIVO
                    UNION ALL
                   SELECT 1 TIPOREG,
                           NNUMEUSUA  IDUSUA,
                           NNUMEPLAN  IDPLAN,
                           NNUMECONT  CONTA,
                           CTIPOCONT  TIPOCONTA,
                           DRECELOTE  DATA_AVISO,
                           TRUNC(DATA_LANCAMENTO) DATA_CONTABIL_LOTE,
                           DATENCONT  DATA_ATENDIMENTO,
                           DPAGAPPRE  DATA_VENCIMENTO,
                           NNUMEPPRE,
                           CCODIUSUA  COD_USUARIO,
                           CNOMEUSUA NOME_USUARIO,
                           C_CPFUSUA  CPF,
                           SUBSTR(GUIAS_POR_CONTA(NNUMECONT),1,30) GUIA,
                           NPROTLOTE  LOTE,
                           CCOMPLOTE  COMPETENCIA,
                           NNUMEPCON,
                           NNUMETAXA,
                           CCODIPMED PROCEDIMENTO,
                           DECODE(CTIPOPMED,'<','MATMED','>','MATMED','') MATMED,
                           DECODE(CTIPOPMED,'=','TAXA','') TAXA,
                           0 TOTAL_COPARTICIPACAO,
                           0 MAIS_VALIA,
                           0 MENOS_VALIA,
                           0 NTXADEVCON,
                           0 VALOR_BRUTO,
                           0 GLOSA_PROCEDIMENTO,
                           0 GLOSAS_TAXA,
                           0 GLOSA_MATMED,
                           0 TOTAL_PAGO,
                           INTEGRA_CTB_PLANO.RETORNA_BENEFICIARIO(DECODE(CBENETITU,'1','B','2','B','3',DECODE(BENEFICIARIO.FUN_USUARIO_HABITUAL(NNUMEUSUA,DCOMPLOTE,NLOCAPRES),'S','H','C'),'5','5','6','F')) BENEFICIARIO,
                           INTEGRA_CTB_PLANO.RETORNA_MODALIDADE(MODALIDADE) MODALIDADE,
                           INTEGRA_CTB_PLANO.RETORNA_LEI(LEI) LEI,
                           INTEGRA_CTB_PLANO.RETORNA_NATUREZA(NATUREZA) NATUREZA,
                           INTEGRA_CTB_PLANO.RETORNA_COBERTURA(COBERTURA) COBERTURA,
                           INTEGRA_CTB_PLANO.RETORNA_REDE(DECODE(CGPAGLOTE,'R','R',REDE)) REDE,
                           INTEGRA_CTB_PLANO.RETORNA_TIPO_DESPESA(TIPO_DESPESA) TIPO_DESPESA,
                           INTEGRA_CTB_PLANO.RETORNA_ATO(ATO_COOPERATIVO) ATO,
                           SUBSTR(CDESCLOTE,1,60) COMP_CONTAB,
                           CGLOSALOTE,
                           NNUMEGLOSA,
                           NNUMEPRES IDPRES,
                           CCGC_PRES CGCPRES,
                           CNOMEPRES PRESTADOR,
                           CCODITITU CONTRATO,
                           NTITUUSUA,
                           CONGENERE_TITU,
                           NNUMEESTAB,
                           SUM(HONORARIOS*FATOR_REDE_PROPRIA(NNUMEPRES,CCOMPLOTE)) TOTAL,
                           PKG_PRESTADOR.RETORNA_CLASSIFICACAOPREST(NNUMEPRES) CLASIFICACAO,
                           INTEGRA_CTB_PLANO.RETORNA_CODIGO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO),
                                                                    MODALIDADE, REDE, LEI, NATUREZA, COBERTURA, TIPO_DESPESA,
                                                                    DECODE(CTPMNCPRE,'G','OG','J','PJ',nvl(CTPMNCPRE,'D')),
                                                                    CTIPOCONT,DATA_LANCAMENTO,ATO_COOPERATIVO) PLANO,
                           FUN_CONTRATO_POOL_DE_RISCO(NNUMETITU, DATA_LANCAMENTO) POOL_DE_RISCO, NNUMETITU, retorna_natureza_juridica(nnumetitu) natureza_jud,
                           case
                             when CTPMNCPRE = 'G' then
                               'Orçamento Global'
                             when CTPMNCPRE = 'P' then
                               'Pacote'
                             when CTPMNCPRE = 'C' then
                               'Captation'
                             else
                               ''
                            end CTPMNCPRE,
                            0 NDTINEVCON,
                            TO_CHAR(NULL) BENEF_CONTABIL,
                            TO_CHAR(NULL) TIPO_CODIGO,
                            TO_CHAR(NULL) MODALIDADE_SIGLA,
                            TO_CHAR(NULL) REDE_SIGLA,
                            TO_CHAR(NULL) LEI_SIGLA,
                            TO_CHAR(NULL) NATUREZA_SIGLA,
                            TO_CHAR(NULL) COBERTURA_SIGLA,
                            TO_CHAR(NULL) TIPO_DESPESA_SIGLA,
                            TO_CHAR(NULL) ATO_SIGLA
                    FROM CTB_EC_2009
                   WHERE CCOMPLOTE = COMPETENCIA
                     AND (DCOMPLOTE >= vDataInicio AND DCOMPLOTE <= vDataFinal)
                     AND NORIGCPRE = reg_cr_hsslote.id_fincpre_origem
                   GROUP BY  NNUMEUSUA,
                             NNUMEPLAN,
                             NNUMECONT,
                             CTIPOCONT,
                             DRECELOTE,
                             TRUNC(DATA_LANCAMENTO),
                             DATENCONT,
                             DPAGAPPRE,
                             NNUMEPPRE,
                             CCODIUSUA,
                             CNOMEUSUA,
                             C_CPFUSUA,
                             SUBSTR(GUIAS_POR_CONTA(NNUMECONT),1,30),
                             NPROTLOTE,
                             CCOMPLOTE,
                             NNUMEPCON,
                             NNUMETAXA,
                             CCODIPMED,
                             DECODE(CTIPOPMED,'<','MATMED','>','MATMED',''),
                             DECODE(CTIPOPMED,'=','TAXA',''),
                             INTEGRA_CTB_PLANO.RETORNA_BENEFICIARIO(DECODE(CBENETITU,'1','B','2','B','3',DECODE(BENEFICIARIO.FUN_USUARIO_HABITUAL(NNUMEUSUA,DCOMPLOTE,NLOCAPRES),'S','H','C'),'5','5','6','F')),
                             INTEGRA_CTB_PLANO.RETORNA_MODALIDADE(MODALIDADE),
                             INTEGRA_CTB_PLANO.RETORNA_LEI(LEI),
                             INTEGRA_CTB_PLANO.RETORNA_NATUREZA(NATUREZA),
                             INTEGRA_CTB_PLANO.RETORNA_COBERTURA(COBERTURA),
                             INTEGRA_CTB_PLANO.RETORNA_REDE(DECODE(CGPAGLOTE,'R','R',REDE)),
                             INTEGRA_CTB_PLANO.RETORNA_TIPO_DESPESA(TIPO_DESPESA),
                             INTEGRA_CTB_PLANO.RETORNA_ATO(ATO_COOPERATIVO),
                             CDESCLOTE,
                             CGLOSALOTE,
                             NNUMEGLOSA,
                             NNUMEPRES,
                             CCGC_PRES,
                             CNOMEPRES,
                             CCODITITU,
                             NTITUUSUA,
                             CONGENERE_TITU,
                             NNUMEESTAB,
                             PKG_PRESTADOR.RETORNA_CLASSIFICACAOPREST(NNUMEPRES),
                             INTEGRA_CTB_PLANO.RETORNA_CODIGO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO),
                                                                      MODALIDADE, REDE, LEI, NATUREZA, COBERTURA, TIPO_DESPESA,
                                                                      DECODE(CTPMNCPRE,'G','OG','J','PJ',nvl(CTPMNCPRE,'D')),
                                                                      CTIPOCONT,DATA_LANCAMENTO,ATO_COOPERATIVO),
                           FUN_CONTRATO_POOL_DE_RISCO(NNUMETITU, DATA_LANCAMENTO), NNUMETITU, retorna_natureza_juridica(nnumetitu), CTPMNCPRE
                    UNION ALL
                   SELECT 2,
                         NNUMEUSUA  IDUSUA,
                         NNUMEPLAN  IDPLAN,
                         NNUMECONT  CONTA,
                         CTIPOCONT  TIPOCONTA,
                         DRECELOTE  DATA_AVISO,
                         TRUNC(DATA_LANCAMENTO) DATA_CONTABIL_LOTE,
                         DATENCONT  DATA_ATENDIMENTO,
                         null       DATA_VENCIMENTO,
                         NNUMEPPRE,
                         CCODIUSUA  COD_USUARIO,
                         CNOMEUSUA NOME_USUARIO,
                         C_CPFUSUA  CPF,
                         SUBSTR(GUIAS_POR_CONTA(NNUMECONT),1,30) GUIA,
                         NPROTLOTE  LOTE,
                         CCOMPLOTE  COMPETENCIA,
                         NNUMEPCON,
                         NNUMETAXA,
                         CCODIPMED PROCEDIMENTO,
                         DECODE(CTIPOPMED,'<','MATMED','>','MATMED','') MATMED,
                         DECODE(CTIPOPMED,'=','TAXA','') TAXA,
                         0 TOTAL_COPARTICIPACAO,
                         0 MAIS_VALIA,
                         0 MENOS_VALIA,
                         0 NTXADEVCON,
                         0 VALOR_BRUTO,
                         SUM(DECODE(CTIPOPMED,'<',0,'>',0,'=',0,HONORARIOS)) GLOSA_PROCEDIMENTO,
                         SUM(DECODE(CTIPOPMED,'=',HONORARIOS,0)) GLOSAS_TAXA,
                         SUM(DECODE(CTIPOPMED,'<',HONORARIOS,'>',HONORARIOS,0)) GLOSA_MATMED,
                         SUM(0) TOTAL_PAGO,
                         INTEGRA_CTB_PLANO.RETORNA_BENEFICIARIO(DECODE(CBENETITU,'1','B','2','B','3',DECODE(BENEFICIARIO.FUN_USUARIO_HABITUAL(NNUMEUSUA,DCOMPLOTE,NLOCAPRES),'S','H','C'),'5','5','6','F')) BENEFICIARIO,
                         INTEGRA_CTB_PLANO.RETORNA_MODALIDADE(MODALIDADE) MODALIDADE,
                         INTEGRA_CTB_PLANO.RETORNA_LEI(LEI) LEI,
                         INTEGRA_CTB_PLANO.RETORNA_NATUREZA(NATUREZA) NATUREZA,
                         INTEGRA_CTB_PLANO.RETORNA_COBERTURA(COBERTURA) COBERTURA,
                         INTEGRA_CTB_PLANO.RETORNA_REDE(DECODE(CGPAGLOTE,'R','R',REDE)) REDE,
                         INTEGRA_CTB_PLANO.RETORNA_TIPO_DESPESA(TIPO_DESPESA) TIPO_DESPESA,
                         INTEGRA_CTB_PLANO.RETORNA_ATO(ATO) ATO,
                         SUBSTR(CDESCLOTE,1,60) COMP_CONTAB,
                         CGLOSALOTE,
                         NNUMEGLOSA,
                         NNUMEPRES IDPRES,
                         CCGC_PRES CGCPRES,
                         CNOMEPRES PRESTADOR,
                         CCODITITU CONTRATO,
                         NTITUUSUA,
                         NNUMECONGE,
                         NNUMEESTAB,
                         SUM(0) TOTAL,
                         PKG_PRESTADOR.RETORNA_CLASSIFICACAOPREST(NNUMEPRES) CLASIFICACAO,
                         INTEGRA_CTB_PLANO.RETORNA_CODIGO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO),
                                                                  MODALIDADE, REDE, LEI, NATUREZA, COBERTURA, TIPO_DESPESA,DECODE(ID_PACOTE,NULL,'G','GP'),
                                                                  CTIPOCONT,DATA_LANCAMENTO,ATO) PLANO,
                         FUN_CONTRATO_POOL_DE_RISCO(NNUMETITU, DATA_LANCAMENTO) POOL_DE_RISCO, NNUMETITU, retorna_natureza_juridica(nnumetitu),
                         case
                           when CTPMNCPRE = 'G' then
                             'Orçamento Global'
                           when CTPMNCPRE = 'P' then
                             'Pacote'
                           when CTPMNCPRE = 'C' then
                             'Captation'
                           else
                             ''
                         end CTPMNCPRE,
                         0 NDTINEVCON,
                         TO_CHAR(NULL) BENEF_CONTABIL,
                         TO_CHAR(NULL) TIPO_CODIGO,
                         TO_CHAR(NULL) MODALIDADE_SIGLA,
                         TO_CHAR(NULL) REDE_SIGLA,
                         TO_CHAR(NULL) LEI_SIGLA,
                         TO_CHAR(NULL) NATUREZA_SIGLA,
                         TO_CHAR(NULL) COBERTURA_SIGLA,
                         TO_CHAR(NULL) TIPO_DESPESA_SIGLA,
                         TO_CHAR(NULL) ATO_SIGLA
                    FROM CTB_EC_GLOSADO_2009
                   WHERE CCOMPLOTE = COMPETENCIA
                     AND (DCOMPLOTE >= vDataInicio AND DCOMPLOTE <= vDataFinal)
                     AND ((CGPAGLOTE <> 'T') or (CGPAGLOTE = 'T' and lotes_rateio = 'S'))
                     AND NVL(CPROVLOTE,'S') = 'S' AND CCTB_CONGE = 'S'
                     AND NNUMELOTE = reg_cr_hsslote.id_lote
                     AND CTIPOCONT <> 'G' --Nao carrego contas que sao recurso de glosa pelo fato de contabilizarem o liquido
                     AND reg_cr_hsslote.id_fincpre_origem IS NULL
                     AND NORIGCPRE IS NULL
                     AND DCOMPLOTE < vVigenciaContabEvcon
                   GROUP BY
                         NNUMEUSUA,
                         NNUMEPLAN,
                         NNUMECONT,
                         CTIPOCONT,
                         DRECELOTE,
                         TRUNC(DATA_LANCAMENTO),
                         DATENCONT,
                         NNUMEPPRE,
                         CCODIUSUA,
                         CNOMEUSUA,
                         C_CPFUSUA,
                         SUBSTR(GUIAS_POR_CONTA(NNUMECONT),1,30) ,
                         NPROTLOTE,
                         CCOMPLOTE,
                         NNUMEPCON,
                         NNUMETAXA,
                         ATO,
                         CCODIPMED,
                         DECODE(CTIPOPMED,'<','MATMED','>','MATMED',''),
                         DECODE(CTIPOPMED,'=','TAXA','') ,
                         INTEGRA_CTB_PLANO.RETORNA_BENEFICIARIO(DECODE(CBENETITU,'1','B','2','B','3',DECODE(BENEFICIARIO.FUN_USUARIO_HABITUAL(NNUMEUSUA,DCOMPLOTE,NLOCAPRES),'S','H','C'),'5','5','6','F')) ,
                         INTEGRA_CTB_PLANO.RETORNA_MODALIDADE(MODALIDADE),
                         INTEGRA_CTB_PLANO.RETORNA_LEI(LEI) ,
                         INTEGRA_CTB_PLANO.RETORNA_NATUREZA(NATUREZA),
                         INTEGRA_CTB_PLANO.RETORNA_COBERTURA(COBERTURA) ,
                         INTEGRA_CTB_PLANO.RETORNA_REDE(DECODE(CGPAGLOTE,'R','R',REDE)) ,
                         INTEGRA_CTB_PLANO.RETORNA_TIPO_DESPESA(TIPO_DESPESA),
                         CDESCLOTE,
                         CGLOSALOTE,
                         NNUMEGLOSA,
                         NNUMEPRES,
                         CCGC_PRES,
                         CNOMEPRES,
                         CCODITITU,
                         NTITUUSUA,
                         NNUMECONGE,
                         NNUMEESTAB,
                         PKG_PRESTADOR.RETORNA_CLASSIFICACAOPREST(NNUMEPRES),
                         INTEGRA_CTB_PLANO.RETORNA_CODIGO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO),
                                                                  MODALIDADE, REDE, LEI, NATUREZA, COBERTURA, TIPO_DESPESA,DECODE(ID_PACOTE,NULL,'G','GP'),
                                                                  CTIPOCONT,DATA_LANCAMENTO,ATO),
                         FUN_CONTRATO_POOL_DE_RISCO(NNUMETITU, DATA_LANCAMENTO), NNUMETITU, retorna_natureza_juridica(nnumetitu), CTPMNCPRE
                   UNION ALL
                  SELECT 2,
                         NNUMEUSUA  IDUSUA,
                         NNUMEPLAN  IDPLAN,
                         NNUMECONT  CONTA,
                         CTIPOCONT  TIPOCONTA,
                         DRECELOTE  DATA_AVISO,
                         TRUNC(DATA_LANCAMENTO) DATA_CONTABIL_LOTE,
                         DATENCONT  DATA_ATENDIMENTO,
                         null       DATA_VENCIMENTO,
                         NNUMEPPRE,
                         CCODIUSUA  COD_USUARIO,
                         CNOMEUSUA NOME_USUARIO,
                         C_CPFUSUA  CPF,
                         SUBSTR(GUIAS_POR_CONTA(NNUMECONT),1,30) GUIA,
                         NPROTLOTE  LOTE,
                         CCOMPLOTE  COMPETENCIA,
                         NNUMEPCON,
                         NNUMETAXA,
                         CCODIPMED PROCEDIMENTO,
                         DECODE(CTIPOPMED,'<','MATMED','>','MATMED','') MATMED,
                         DECODE(CTIPOPMED,'=','TAXA','') TAXA,
                         0 TOTAL_COPARTICIPACAO,
                         0 MAIS_VALIA,
                         0 MENOS_VALIA,
                         0 NTXADEVCON,
                         0 VALOR_BRUTO,
                         SUM(DECODE(CTIPOPMED,'<',0,'>',0,'=',0,HONORARIOS)) GLOSA_PROCEDIMENTO,
                         SUM(DECODE(CTIPOPMED,'=',HONORARIOS,0)) GLOSAS_TAXA,
                         SUM(DECODE(CTIPOPMED,'<',HONORARIOS,'>',HONORARIOS,0)) GLOSA_MATMED,
                         SUM(0) TOTAL_PAGO,
                         INTEGRA_CTB_PLANO.RETORNA_BENEFICIARIO(DECODE(CBENETITU,'1','B','2','B','3',DECODE(BENEFICIARIO.FUN_USUARIO_HABITUAL(NNUMEUSUA,DCOMPLOTE,NLOCAPRES),'S','H','C'),'5','5','6','F')) BENEFICIARIO,
                         INTEGRA_CTB_PLANO.RETORNA_MODALIDADE(MODALIDADE) MODALIDADE,
                         INTEGRA_CTB_PLANO.RETORNA_LEI(LEI) LEI,
                         INTEGRA_CTB_PLANO.RETORNA_NATUREZA(NATUREZA) NATUREZA,
                         INTEGRA_CTB_PLANO.RETORNA_COBERTURA(COBERTURA) COBERTURA,
                         INTEGRA_CTB_PLANO.RETORNA_REDE(DECODE(CGPAGLOTE,'R','R',REDE)) REDE,
                         INTEGRA_CTB_PLANO.RETORNA_TIPO_DESPESA(TIPO_DESPESA) TIPO_DESPESA,
                         INTEGRA_CTB_PLANO.RETORNA_ATO(ATO) ATO,
                         SUBSTR(CDESCLOTE,1,60) COMP_CONTAB,
                         CGLOSALOTE,
                         NNUMEGLOSA,
                         NNUMEPRES IDPRES,
                         CCGC_PRES CGCPRES,
                         CNOMEPRES PRESTADOR,
                         CCODITITU CONTRATO,
                         NTITUUSUA,
                         NNUMECONGE,
                         NNUMEESTAB,
                         SUM(0) TOTAL,
                         PKG_PRESTADOR.RETORNA_CLASSIFICACAOPREST(NNUMEPRES) CLASIFICACAO,
                         INTEGRA_CTB_PLANO.RETORNA_CODIGO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO),
                                                                  MODALIDADE, REDE, LEI, NATUREZA, COBERTURA, TIPO_DESPESA,DECODE(ID_PACOTE,NULL,'G','GP'),
                                                                  CTIPOCONT,DATA_LANCAMENTO,ATO) PLANO,
                         FUN_CONTRATO_POOL_DE_RISCO(NNUMETITU, DATA_LANCAMENTO) POOL_DE_RISCO, NNUMETITU, retorna_natureza_juridica(nnumetitu),
                         case
                           when CTPMNCPRE = 'G' then
                             'Orçamento Global'
                           when CTPMNCPRE = 'P' then
                             'Pacote'
                           when CTPMNCPRE = 'C' then
                             'Captation'
                           else
                             ''
                         end CTPMNCPRE,
                         0 NDTINEVCON,
                         TO_CHAR(NULL) BENEF_CONTABIL,
                         TO_CHAR(NULL) TIPO_CODIGO,
                         TO_CHAR(NULL) MODALIDADE_SIGLA,
                         TO_CHAR(NULL) REDE_SIGLA,
                         TO_CHAR(NULL) LEI_SIGLA,
                         TO_CHAR(NULL) NATUREZA_SIGLA,
                         TO_CHAR(NULL) COBERTURA_SIGLA,
                         TO_CHAR(NULL) TIPO_DESPESA_SIGLA,
                         TO_CHAR(NULL) ATO_SIGLA
                    FROM CTB_EC_GLOSADO_2009
                   WHERE CCOMPLOTE = COMPETENCIA
                     AND (DCOMPLOTE >= vDataInicio AND DCOMPLOTE <= vDataFinal)
                     AND NORIGCPRE = reg_cr_hsslote.id_fincpre_origem
                     AND DCOMPLOTE < vVigenciaContabEvcon
                   GROUP BY
                         NNUMEUSUA,
                         NNUMEPLAN,
                         NNUMECONT,
                         CTIPOCONT,
                         DRECELOTE,
                         TRUNC(DATA_LANCAMENTO),
                         DATENCONT,
                         NNUMEPPRE,
                         CCODIUSUA,
                         CNOMEUSUA,
                         C_CPFUSUA,
                         SUBSTR(GUIAS_POR_CONTA(NNUMECONT),1,30) ,
                         NPROTLOTE,
                         CCOMPLOTE,
                         NNUMEPCON,
                         NNUMETAXA,
                         ATO,
                         CCODIPMED,
                         DECODE(CTIPOPMED,'<','MATMED','>','MATMED',''),
                         DECODE(CTIPOPMED,'=','TAXA','') ,
                         INTEGRA_CTB_PLANO.RETORNA_BENEFICIARIO(DECODE(CBENETITU,'1','B','2','B','3',DECODE(BENEFICIARIO.FUN_USUARIO_HABITUAL(NNUMEUSUA,DCOMPLOTE,NLOCAPRES),'S','H','C'),'5','5','6','F')) ,
                         INTEGRA_CTB_PLANO.RETORNA_MODALIDADE(MODALIDADE),
                         INTEGRA_CTB_PLANO.RETORNA_LEI(LEI) ,
                         INTEGRA_CTB_PLANO.RETORNA_NATUREZA(NATUREZA),
                         INTEGRA_CTB_PLANO.RETORNA_COBERTURA(COBERTURA) ,
                         INTEGRA_CTB_PLANO.RETORNA_REDE(DECODE(CGPAGLOTE,'R','R',REDE)) ,
                         INTEGRA_CTB_PLANO.RETORNA_TIPO_DESPESA(TIPO_DESPESA),
                         CDESCLOTE,
                         CGLOSALOTE,
                         NNUMEGLOSA,
                         NNUMEPRES,
                         CCGC_PRES,
                         CNOMEPRES,
                         CCODITITU,
                         NTITUUSUA,
                         NNUMECONGE,
                         NNUMEESTAB,
                         PKG_PRESTADOR.RETORNA_CLASSIFICACAOPREST(NNUMEPRES),
                         INTEGRA_CTB_PLANO.RETORNA_CODIGO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO),
                                                                  MODALIDADE, REDE, LEI, NATUREZA, COBERTURA, TIPO_DESPESA,DECODE(ID_PACOTE,NULL,'G','GP'),
                                                                  CTIPOCONT,DATA_LANCAMENTO,ATO),
                         FUN_CONTRATO_POOL_DE_RISCO(NNUMETITU, DATA_LANCAMENTO), NNUMETITU, retorna_natureza_juridica(nnumetitu), CTPMNCPRE
                   UNION ALL
                  SELECT 2,
                         NNUMEUSUA  IDUSUA,
                         NNUMEPLAN  IDPLAN,
                         NNUMECONT  CONTA,
                         CTIPOCONT  TIPOCONTA,
                         DRECELOTE  DATA_AVISO,
                         TRUNC(DATA_LANCAMENTO) DATA_CONTABIL_LOTE,
                         DATENCONT  DATA_ATENDIMENTO,
                         null       DATA_VENCIMENTO,
                         NNUMEPPRE,
                         CCODIUSUA  COD_USUARIO,
                         CNOMEUSUA NOME_USUARIO,
                         C_CPFUSUA  CPF,
                         SUBSTR(GUIAS_POR_CONTA(NNUMECONT),1,30) GUIA,
                         NPROTLOTE  LOTE,
                         CCOMPLOTE  COMPETENCIA,
                         NNUMEPCON,
                         NNUMETAXA,
                         CCODIPMED PROCEDIMENTO,
                         DECODE(CTIPOPMED,'<','MATMED','>','MATMED','') MATMED,
                         DECODE(CTIPOPMED,'=','TAXA','') TAXA,
                         0 TOTAL_COPARTICIPACAO,
                         0 MAIS_VALIA,
                         0 MENOS_VALIA,
                         0 NTXADEVCON,
                         0 VALOR_BRUTO,
                         SUM(DECODE(CTIPOPMED,'<',0,'>',0,'=',0,HONORARIOS)) GLOSA_PROCEDIMENTO,
                         SUM(DECODE(CTIPOPMED,'=',HONORARIOS,0)) GLOSAS_TAXA,
                         SUM(DECODE(CTIPOPMED,'<',HONORARIOS,'>',HONORARIOS,0)) GLOSA_MATMED,
                         SUM(0) TOTAL_PAGO,
                         INTEGRA_CTB_PLANO.RETORNA_BENEFICIARIO(DECODE(CBENETITU,'1','B','2','B','3',DECODE(BENEFICIARIO.FUN_USUARIO_HABITUAL(NNUMEUSUA,DCOMPLOTE,NLOCAPRES),'S','H','C'),'5','5','6','F')) BENEFICIARIO,
                         INTEGRA_CTB_PLANO.RETORNA_MODALIDADE(MODALIDADE) MODALIDADE,
                         INTEGRA_CTB_PLANO.RETORNA_LEI(LEI) LEI,
                         INTEGRA_CTB_PLANO.RETORNA_NATUREZA(NATUREZA) NATUREZA,
                         INTEGRA_CTB_PLANO.RETORNA_COBERTURA(COBERTURA) COBERTURA,
                         INTEGRA_CTB_PLANO.RETORNA_REDE(DECODE(CGPAGLOTE,'R','R',REDE)) REDE,
                         INTEGRA_CTB_PLANO.RETORNA_TIPO_DESPESA(TIPO_DESPESA) TIPO_DESPESA,
                         INTEGRA_CTB_PLANO.RETORNA_ATO(ATO) ATO,
                         SUBSTR(CDESCLOTE,1,60) COMP_CONTAB,
                         CGLOSALOTE,
                         NNUMEGLOSA,
                         NNUMEPRES IDPRES,
                         CCGC_PRES CGCPRES,
                         CNOMEPRES PRESTADOR,
                         CCODITITU CONTRATO,
                         NTITUUSUA,
                         NNUMECONGE,
                         NNUMEESTAB,
                         SUM(0) TOTAL,
                         PKG_PRESTADOR.RETORNA_CLASSIFICACAOPREST(NNUMEPRES) CLASIFICACAO,
                         INTEGRA_CTB_PLANO.RETORNA_CODIGO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO),
                                                                  MODALIDADE, REDE, LEI, NATUREZA, COBERTURA, TIPO_DESPESA,DECODE(null,NULL,'G','GP'),
                                                                  CTIPOCONT,DATA_LANCAMENTO,ATO) PLANO,
                         FUN_CONTRATO_POOL_DE_RISCO(NNUMETITU, DATA_LANCAMENTO) POOL_DE_RISCO, NNUMETITU, retorna_natureza_juridica(nnumetitu),
                         case
                           when CTPMNCPRE = 'G' then
                             'Orçamento Global'
                           when CTPMNCPRE = 'P' then
                             'Pacote'
                           when CTPMNCPRE = 'C' then
                             'Captation'
                           else
                             ''
                         end CTPMNCPRE,
                         0 NDTINEVCON,
                         TO_CHAR(NULL) BENEF_CONTABIL,
                         TO_CHAR(NULL) TIPO_CODIGO,
                         TO_CHAR(NULL) MODALIDADE_SIGLA,
                         TO_CHAR(NULL) REDE_SIGLA,
                         TO_CHAR(NULL) LEI_SIGLA,
                         TO_CHAR(NULL) NATUREZA_SIGLA,
                         TO_CHAR(NULL) COBERTURA_SIGLA,
                         TO_CHAR(NULL) TIPO_DESPESA_SIGLA,
                         TO_CHAR(NULL) ATO_SIGLA
                   FROM CTB_EC_2009
                  WHERE CCOMPLOTE = COMPETENCIA
                    AND (DCOMPLOTE >= vDataInicio AND DCOMPLOTE <= vDataFinal)
                    AND NGLOSEVCON > 0
                    AND NNUMELOTE = reg_cr_hsslote.id_lote
                    AND reg_cr_hsslote.id_fincpre_origem IS NULL
                    AND DCOMPLOTE >= vVigenciaContabEvcon
                  GROUP BY
                       NNUMEUSUA,
                       NNUMEPLAN,
                       NNUMECONT,
                       CTIPOCONT,
                       DRECELOTE,
                       TRUNC(DATA_LANCAMENTO),
                       DATENCONT,
                       NNUMEPPRE,
                       CCODIUSUA,
                       CNOMEUSUA,
                       C_CPFUSUA,
                       SUBSTR(GUIAS_POR_CONTA(NNUMECONT),1,30) ,
                       NPROTLOTE,
                       CCOMPLOTE,
                       NNUMEPCON,
                       NNUMETAXA,
                       ATO,
                       CCODIPMED,
                       DECODE(CTIPOPMED,'<','MATMED','>','MATMED',''),
                       DECODE(CTIPOPMED,'=','TAXA','') ,
                       INTEGRA_CTB_PLANO.RETORNA_BENEFICIARIO(DECODE(CBENETITU,'1','B','2','B','3',DECODE(BENEFICIARIO.FUN_USUARIO_HABITUAL(NNUMEUSUA,DCOMPLOTE,NLOCAPRES),'S','H','C'),'5','5','6','F')) ,
                       INTEGRA_CTB_PLANO.RETORNA_MODALIDADE(MODALIDADE),
                       INTEGRA_CTB_PLANO.RETORNA_LEI(LEI) ,
                       INTEGRA_CTB_PLANO.RETORNA_NATUREZA(NATUREZA),
                       INTEGRA_CTB_PLANO.RETORNA_COBERTURA(COBERTURA) ,
                       INTEGRA_CTB_PLANO.RETORNA_REDE(DECODE(CGPAGLOTE,'R','R',REDE)) ,
                       INTEGRA_CTB_PLANO.RETORNA_TIPO_DESPESA(TIPO_DESPESA),
                       CDESCLOTE,
                       CGLOSALOTE,
                       NNUMEGLOSA,
                       NNUMEPRES,
                       CCGC_PRES,
                       CNOMEPRES,
                       CCODITITU,
                       NTITUUSUA,
                       NNUMECONGE,
                       NNUMEESTAB,
                       PKG_PRESTADOR.RETORNA_CLASSIFICACAOPREST(NNUMEPRES),
                       INTEGRA_CTB_PLANO.RETORNA_CODIGO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO),
                                                                MODALIDADE, REDE, LEI, NATUREZA, COBERTURA, TIPO_DESPESA,DECODE(null,NULL,'G','GP'),
                                                                CTIPOCONT,DATA_LANCAMENTO,ATO),
                       FUN_CONTRATO_POOL_DE_RISCO(NNUMETITU, DATA_LANCAMENTO), NNUMETITU, retorna_natureza_juridica(nnumetitu), CTPMNCPRE

                   ORDER BY CONTA, NNUMEPCON) loop

        Glosa            := 0;
        continua_filtro  := 'S';
        v_Cpf_Cnpj_Contr := '';

        open cr_abertura(nvl(reg.data_contabil_lote,sysdate));
        fetch cr_abertura into id_abertura;
        close cr_abertura;

        if v_cce__conf = '10' then
          vTotal := reg.total - reg.ndtinevcon;
        else
          vTotal := reg.total;
        end if;

        -- filtros fora do SQL
        if length(idcongenere) > 0 then
          if reg.CONGENERE_TITU is null then
            continua_filtro := 'N';
          else
            open cr_temp(reg.CONGENERE_TITU);
            fetch cr_temp into v_id_congenere;
            if cr_temp%notfound then
              continua_filtro := 'N';
            end if;
            close cr_temp;
          end if;
        end if;

        AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_COMP_ATEND_LOTE := reg_cr_hsslote.ccatelote;

        if continua_filtro = 'S' then
          if reg.tiporeg = 1 then
            if ((reg.NNUMEGLOSA is null) or ((reg.NNUMEGLOSA > 0) and (reg.CGLOSALOTE not in ('2','3','4','5','7') ))) and
               (reg.DATA_CONTABIL_LOTE < '01/01/2022')then

              reg.TOTAL_COPARTICIPACAO := 0;
              reg.MAIS_VALIA           := 0;
              reg.MENOS_VALIA          := 0;

              if reg.nnumepcon > 0 then
                if (reg.nnumepcon <> v_id_pcon) then
                  select sum(nvl(nfranpcon,0)) into reg.TOTAL_COPARTICIPACAO from hsspcon
                   where nnumepcon = reg.nnumepcon;
                  v_id_pcon := reg.nnumepcon;
                else
                  reg.TOTAL_COPARTICIPACAO := 0;
                end if;
              elsif reg.nnumetaxa > 0 then
                select sum(nvl(nfrantcon,0)) into reg.TOTAL_COPARTICIPACAO from hsstcon
                 where nnumecont = reg.conta;
              elsif (REG.MATMED = 'MATMED') then
                select sum(nvl(NFRMMCONT,0)) into reg.TOTAL_COPARTICIPACAO from hsscont
                 where nnumecont = reg.conta;

                if reg.TOTAL_COPARTICIPACAO = 0 then
                  select sum(nuvalmcon) + sum(ntvalmcon) into reg.TOTAL_COPARTICIPACAO
                    from hssmcon
                   where nnumecont = reg.conta;
                end if;
              end if;
            end if;

            if Reg.NNUMEGLOSA > 0 then
              if FATOR_REDE_PROPRIA(reg.IDPRES,competencia) = 1 then -- não busco glosa da rede própria, pois a contabilização é feita pelo líquido
                if reg.nnumepcon > 0 then
                  Glosa := total_glosas_id(reg.nnumeglosa);
                elsif reg.nnumetaxa > 0 then
                  Glosa := total_glosas_id(reg.nnumeglosa);
                elsif (reg.MATMED = 'MATMED') then
                  Glosa := total_glosas_id(reg.nnumeglosa);
                end if;
              else
                Glosa := 0;
              end if;
            end if;

            if reg.CGLOSALOTE not in ('2','3','4','5','7') and (reg.TIPOCONTA <> 'G') then
              reg.VALOR_BRUTO := vTotal + Glosa;
            elsif (reg.TIPOCONTA <> 'G') then
              reg.VALOR_BRUTO := vTotal;
            elsif (reg.TIPOCONTA = 'G') and (v_recurso_glosa = 'D') then
              -- Se contabilizo o recurso de glosa na conta de DESPESA entao demonstro na coluna de valor bruto com valor positivo
              reg.VALOR_BRUTO := vTotal;
            elsif (reg.TIPOCONTA = 'G') and (v_recurso_glosa = 'G') then
              -- Se contabilizo o recurso de glosa na conta de GLOSA entao demonstro na coluna de Glosa com valor negativo
              if (FATOR_REDE_PROPRIA(reg.IDPRES,competencia) = 1) then -- não busco glosa da rede própria, pois a contabilização é feita pelo líquido
                if reg.nnumepcon > 0 then
                  reg.GLOSA_PROCEDIMENTO := (vTotal * -1);
                elsif reg.nnumetaxa > 0 then
                  reg.GLOSAS_TAXA := (vTotal * -1);
                elsif (reg.MATMED = 'MATMED') then
                  reg.GLOSA_MATMED := (vTotal * -1);
                end if;
              else
                reg.GLOSA_PROCEDIMENTO := 0;
                reg.GLOSAS_TAXA := 0;
                reg.GLOSA_MATMED := 0;
              end if;

              reg.VALOR_BRUTO := 0;

            end if;

          elsif reg.TIPOREG = 2 then
            if FATOR_REDE_PROPRIA(reg.IDPRES,competencia) = 1 then -- não busco glosa da rede própria, pois a contabilização é feita pelo líquido
              if reg.CGLOSALOTE not in ('2','3','4','5','7') then
                reg.VALOR_BRUTO := reg.GLOSA_PROCEDIMENTO + reg.GLOSAS_TAXA + reg.GLOSA_MATMED;
              end if;
            else
              reg.GLOSA_PROCEDIMENTO := 0;
              reg.GLOSAS_TAXA := 0;
              reg.GLOSA_MATMED := 0;
            end if;
          end if;

          if reg.idplan > 0 then
            RegPlan := Retorna_Registro_Plano(reg.idplan);
          end if;

          CgcCpfPres := nvl(reg.CGCPRES,pkg_prestador.retorna_cpfPrestador(reg.IDPRES));

          AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_AVISO           := REG.DATA_AVISO;
          AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_ATENDIMENTO     := REG.DATA_ATENDIMENTO;
          AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_PAGAMENTO       := retornaPgtoPPRE(REG.NNUMEPPRE);

          v_data := null;

          if nvl(reg.nnumeppre,0) > 0 and reg.data_vencimento is null then  --Para glosas não temos o DPAGAPPRE na CTBEVGLO
            select dpagappre into v_data
              from finppre
             where nnumeppre = reg.nnumeppre;

            AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_VENCIMENTO      := v_data;
          else
            AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_VENCIMENTO      := REG.DATA_VENCIMENTO;
          end if;

          v_data := null;

          if nvl(reg.nnumepcon,0) > 0 then
            select drealpcon into v_data
              from hsspcon
             where nnumepcon = reg.nnumepcon;
          else
            v_data := reg.data_atendimento;
          end if;

          AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_REALIZADO := v_data;

          SELECT MAX(CNUMEPPRE) INTO AUX_tab_LIVRO(AUX_ind_LIVRO).NUMERO_RPA FROM FINPPRE WHERE NNUMEPPRE = reg.nnumeppre;

          AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_CONTABIL_LOTE   := REG.DATA_CONTABIL_LOTE;
          AUX_tab_LIVRO(AUX_ind_LIVRO).COD_USUARIO          := REG.COD_USUARIO;
          AUX_tab_LIVRO(AUX_ind_LIVRO).NOME_USUARIO         := REG.NOME_USUARIO;
          AUX_tab_LIVRO(AUX_ind_LIVRO).REGISTROPLANO        := RegPlan;
          AUX_tab_LIVRO(AUX_ind_LIVRO).CPF                  := REG.CPF;
          AUX_tab_LIVRO(AUX_ind_LIVRO).CONTA                := REG.CONTA;
          AUX_tab_LIVRO(AUX_ind_LIVRO).GUIA                 := REG.GUIA;
          AUX_tab_LIVRO(AUX_ind_LIVRO).LOTE                 := REG.LOTE;
          AUX_tab_LIVRO(AUX_ind_LIVRO).COMPETENCIA          := REG.COMPETENCIA;
          AUX_tab_LIVRO(AUX_ind_LIVRO).PROCEDIMENTO         := REG.PROCEDIMENTO;
          AUX_tab_LIVRO(AUX_ind_LIVRO).MATMED               := REG.MATMED;
          AUX_tab_LIVRO(AUX_ind_LIVRO).TAXA                 := REG.NNUMETAXA;

          if p_copart_mes = 'S' then
            AUX_tab_LIVRO(AUX_ind_LIVRO).TOTAL_COPARTICIPACAO := 0;
          else
            v_ccobrcont := '';
            select ccobrcont into v_ccobrcont
              from hsscont
             where hsscont.nnumecont = reg.conta;

            if nvl(v_ccobrcont,'M') in ('E','X') then
              AUX_tab_LIVRO(AUX_ind_LIVRO).TOTAL_COPARTICIPACAO := 0;  --Copart cobrada na mensalidade  ou não cobrada
            else
            AUX_tab_LIVRO(AUX_ind_LIVRO).TOTAL_COPARTICIPACAO := REG.TOTAL_COPARTICIPACAO;
          end if;
          end if;

          AUX_tab_LIVRO(AUX_ind_LIVRO).MAIS_VALIA  := REG.MAIS_VALIA ;
          AUX_tab_LIVRO(AUX_ind_LIVRO).MENOS_VALIA := REG.MENOS_VALIA;

          if p_copart_mes = 'N' then
            select min(competencia_base_rn314) into AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_CONTABIL_COPART from ctb_ce_composicao
             where id_conta = reg.conta;
          else
            AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_CONTABIL_COPART := '';
          end if;

          AUX_tab_LIVRO(AUX_ind_LIVRO).VALOR_BRUTO          := REG.VALOR_BRUTO;
          AUX_tab_LIVRO(AUX_ind_LIVRO).GLOSATOTAL           := nvl(REG.GLOSA_PROCEDIMENTO,0) + nvl(REG.GLOSAS_TAXA,0) + nvl(REG.GLOSA_MATMED,0);
          AUX_tab_LIVRO(AUX_ind_LIVRO).TOTAL_PAGO           := vTotal;
          AUX_tab_LIVRO(AUX_ind_LIVRO).LIQUIDO              := NVL(REG.VALOR_BRUTO,0) - nvl(REG.GLOSA_PROCEDIMENTO,0) - nvl(REG.GLOSAS_TAXA,0) - nvl(REG.GLOSA_MATMED,0);
          AUX_tab_LIVRO(AUX_ind_LIVRO).BENEFICIARIO         := REG.BENEFICIARIO;
          AUX_tab_LIVRO(AUX_ind_LIVRO).MODALIDADE           := REG.MODALIDADE;
          AUX_tab_LIVRO(AUX_ind_LIVRO).LEI                  := REG.LEI;
          AUX_tab_LIVRO(AUX_ind_LIVRO).NATUREZA             := REG.NATUREZA;
          AUX_tab_LIVRO(AUX_ind_LIVRO).COBERTURA            := REG.COBERTURA;
          AUX_tab_LIVRO(AUX_ind_LIVRO).REDE                 := REG.REDE;
          AUX_tab_LIVRO(AUX_ind_LIVRO).TIPO_DESPESA         := REG.TIPO_DESPESA;
          AUX_tab_LIVRO(AUX_ind_LIVRO).ATO                  := REG.ATO;
          AUX_tab_LIVRO(AUX_ind_LIVRO).COMP_CONTAB          := REG.COMP_CONTAB;
          AUX_tab_LIVRO(AUX_ind_LIVRO).PRESTADOR            := REG.PRESTADOR;
          AUX_tab_LIVRO(AUX_ind_LIVRO).CGCCNPFPRES          := CgcCpfPres;
          AUX_tab_LIVRO(AUX_ind_LIVRO).CONTRATO             := REG.CONTRATO;
          AUX_tab_LIVRO(AUX_ind_LIVRO).CLASSIFICACAO        := REG.CLASIFICACAO;
          AUX_tab_LIVRO(AUX_ind_LIVRO).CODIGO_PLANO         := REG.PLANO;
          AUX_tab_LIVRO(AUX_ind_LIVRO).ESTABELECIMENTO      := REG.NNUMEESTAB;
          AUX_tab_LIVRO(AUX_ind_LIVRO).DESCRICAO_ESTAB      := retorna_nome_estabelecimento(REG.NNUMEESTAB);
          AUX_tab_LIVRO(AUX_ind_LIVRO).POOL_DE_RISCO        := REG.POOL_DE_RISCO;
          AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_CRIACAO         := SYSDATE;
          AUX_tab_LIVRO(AUX_ind_LIVRO).CONGENERE_TITU       := REG.CONGENERE_TITU;
          AUX_tab_LIVRO(AUX_ind_LIVRO).LOTES_RATEIO         := LOTES_RATEIO;
          AUX_tab_LIVRO(AUX_ind_LIVRO).NNUMELOTE            := reg_cr_hsslote.id_lote;
          AUX_tab_LIVRO(AUX_ind_LIVRO).COPART_MES           := P_COPART_MES;
          AUX_tab_LIVRO(AUX_ind_LIVRO).ORIGEM_REGISTRO      := REG.CTPMNCPRE;

          open  cr_dados_contrato(reg.nnumetitu);
          fetch cr_dados_contrato into v_Cpf_Cnpj_Contr;
          close cr_dados_contrato;

          AUX_tab_LIVRO(AUX_ind_LIVRO).CPF_CNPJ_CONTR       := v_Cpf_Cnpj_Contr;

          open  cr_dados_empresa(reg.nnumetitu);
          fetch cr_dados_empresa into v_Caepf_Contr;
          close cr_dados_empresa;

          AUX_tab_LIVRO(AUX_ind_LIVRO).CAEPF_CEI            := v_Caepf_Contr;

          v_cidade_benef := null;
          v_codigo_benef := null;
          v_nome_benef   := null;
          if reg.ntituusua > 0 then
            open cr_dados_titular(reg.ntituusua);
            fetch cr_dados_titular into v_cidade_benef,v_codigo_benef,v_nome_benef;
            close cr_dados_titular;
          end if;

          AUX_tab_LIVRO(AUX_ind_LIVRO).CIDADE_BENEF         := v_cidade_benef;
          AUX_tab_LIVRO(AUX_ind_LIVRO).CODIGO_TITULAR       := v_codigo_benef;
          AUX_tab_LIVRO(AUX_ind_LIVRO).NOME_TITULAR         := v_nome_benef;

          v_ccodicid_ := ' ';
          v_cdesccid_ := ' ';

          open cr_cid(reg.conta);
          loop
            fetch cr_cid into v_ccodicid_;
          exit when cr_cid%notfound;
            if (nvl(v_cdesccid_,' ') <> ' ') and (nvl(v_ccodicid_,' ') <> ' ') then
              v_cdesccid_ := v_cdesccid_ || ',';
            end if;
            v_cdesccid_ := v_cdesccid_ || v_ccodicid_;
          end loop;
          close cr_cid;

          AUX_tab_LIVRO(AUX_ind_LIVRO).CODIGO_CID := v_cdesccid_;

          if (v_cce__conf = '10') then
            if (reg.ndtinevcon > 0) then
              vContaTaxaIntercambio := integra_ctb_plano.retorna_codigo_despesa(reg.benef_contabil,
                                                                                reg.modalidade_sigla,
                                                                                reg.rede_sigla,
                                                                                reg.lei_sigla,
                                                                                reg.natureza_sigla,
                                                                                reg.cobertura_sigla,
                                                                                reg.tipo_despesa_sigla,
                                                                                'TA',
                                                                                reg.tipo_codigo,
                                                                                null,
                                                                                reg.ato_sigla);

              AUX_tab_LIVRO(AUX_ind_LIVRO).CONTA_TAXA_INTERCAMBIO := vContaTaxaIntercambio;
              AUX_tab_LIVRO(AUX_ind_LIVRO).VALOR_TAXA_INTERCAMBIO := reg.ndtinevcon;
            end if;

            if (reg.benef_contabil = 'B') or (reg.benef_contabil = 'F') then  --Contabilização apenas para beneficiários locais
              if (reg.TOTAL_COPARTICIPACAO > 0) then
                AUX_tab_LIVRO(AUX_ind_LIVRO).NCOCOPLANO := retorna_codigo_contabil(integra_ctb_plano.conta_contabil_plpla_copla(id_abertura,
                                                                                                     null,
                                                                                                     reg.benef_contabil,
                                                                                                     reg.lei_sigla,
                                                                                                     reg.modalidade_sigla,
                                                                                                     reg.natureza_sigla,
                                                                                                     reg.cobertura_sigla,
                                                                                                     19,
                                                                                                     null));
              end if;

              if (reg.ntxadevcon > 0) then
                AUX_tab_LIVRO(AUX_ind_LIVRO).NRTAXPLANO := integra_ctb_plano.retorna_codigo_despesa(reg.benef_contabil,
                                                                                                    reg.modalidade_sigla,
                                                                                                    reg.rede_sigla,
                                                                                                    reg.lei_sigla,
                                                                                                    reg.natureza_sigla,
                                                                                                    reg.cobertura_sigla,
                                                                                                    reg.tipo_despesa_sigla,
                                                                                                    'T',
                                                                                                    reg.tipo_codigo,
                                                                                                    null,
                                                                                                    reg.ato_sigla);
                AUX_tab_LIVRO(AUX_ind_LIVRO).NTXADEVCON := reg.ntxadevcon;
              end if;
            end if;
          end if;

          AUX_ind_LIVRO := AUX_ind_LIVRO + 1;

          if (aux_tab_livro is not null) and (aux_tab_livro.count > 9999) then
            begin
              forall i_registro in aux_tab_livro.first..aux_tab_livro.last
                insert /*+ APPEND_VALUES */ into tmp_livroimpressao values aux_tab_livro(i_registro);
            exception
              when others then
                raise_application_error(-20500,'Erro ao Inserir TMP_LIVROIMPRESSAO. '||sqlerrm);
            end;
            aux_tab_livro.delete;
            aux_ind_livro := 1;
            commit;
          end if;

         if (reg.tiporeg = 1) and (v_contacopart <> reg.conta) and (p_copart_mes = 'S') then

            open cr_mensalidade_conta(reg.conta);
            loop
             fetch cr_mensalidade_conta into v_mensalidade;
             exit when cr_mensalidade_conta%notfound;

              for copartmes in (select competencia_base_rn314, valor,
                                       retorna_codigo_contabil(integra_ctb_plano.conta_contabil_mensalidade(ce.cbenetitu,ce.clei_plan,ce.cmodaplan,
                                                                                                            ce.cnatutitu,ce.ccobeplan,ce.rede,ce.tipo_despesa,
                                                                                                            ce.nnumetitu,ce.nnumepaga,3,ce.sequencia,ce.id,
                                                                                                            ce.tipo_pessoa,ce.valor,ce.despesa,hsspaga.dpagapaga,
                                                                                                            ce.data_credito,vDataInicio,NULL,NULL,'N',ce.ato,NULL)) receita
                                  from ctb_ce_composicao ce, hsspaga
                                 where valor <> 0
                                   and id_conta = reg.conta
                                   and ce.nnumepaga = v_mensalidade
                                   and ce.nnumepaga = hsspaga.nnumepaga) loop

                AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_COMP_ATEND_LOTE := reg_cr_hsslote.ccatelote;
                AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_AVISO           := REG.DATA_AVISO;
                AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_ATENDIMENTO     := REG.DATA_ATENDIMENTO;
                AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_PAGAMENTO       := retornaPgtoPPRE(REG.NNUMEPPRE);
                AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_VENCIMENTO      := REG.DATA_VENCIMENTO;
                AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_CONTABIL_LOTE   := REG.DATA_CONTABIL_LOTE;
                AUX_tab_LIVRO(AUX_ind_LIVRO).COD_USUARIO          := REG.COD_USUARIO;
                AUX_tab_LIVRO(AUX_ind_LIVRO).NOME_USUARIO         := REG.NOME_USUARIO;
                AUX_tab_LIVRO(AUX_ind_LIVRO).REGISTROPLANO        := RegPlan;
                AUX_tab_LIVRO(AUX_ind_LIVRO).CPF                  := REG.CPF;
                AUX_tab_LIVRO(AUX_ind_LIVRO).CONTA                := REG.CONTA;
                AUX_tab_LIVRO(AUX_ind_LIVRO).GUIA                 := REG.GUIA;
                AUX_tab_LIVRO(AUX_ind_LIVRO).LOTE                 := REG.LOTE;
                AUX_tab_LIVRO(AUX_ind_LIVRO).COMPETENCIA          := REG.COMPETENCIA;
                AUX_tab_LIVRO(AUX_ind_LIVRO).BENEFICIARIO         := REG.BENEFICIARIO;
                AUX_tab_LIVRO(AUX_ind_LIVRO).MODALIDADE           := REG.MODALIDADE;
                AUX_tab_LIVRO(AUX_ind_LIVRO).LEI                  := REG.LEI;
                AUX_tab_LIVRO(AUX_ind_LIVRO).NATUREZA             := REG.NATUREZA;
                AUX_tab_LIVRO(AUX_ind_LIVRO).COBERTURA            := REG.COBERTURA;
                AUX_tab_LIVRO(AUX_ind_LIVRO).REDE                 := REG.REDE;
                AUX_tab_LIVRO(AUX_ind_LIVRO).TIPO_DESPESA         := REG.TIPO_DESPESA;
                AUX_tab_LIVRO(AUX_ind_LIVRO).ATO                  := REG.ATO;
                AUX_tab_LIVRO(AUX_ind_LIVRO).COMP_CONTAB          := REG.COMP_CONTAB;
                AUX_tab_LIVRO(AUX_ind_LIVRO).PRESTADOR            := REG.PRESTADOR;
                AUX_tab_LIVRO(AUX_ind_LIVRO).CGCCNPFPRES          := CgcCpfPres;
                AUX_tab_LIVRO(AUX_ind_LIVRO).CONTRATO             := REG.CONTRATO;
                AUX_tab_LIVRO(AUX_ind_LIVRO).CLASSIFICACAO        := REG.CLASIFICACAO;
                AUX_tab_LIVRO(AUX_ind_LIVRO).ESTABELECIMENTO      := REG.NNUMEESTAB;
                AUX_tab_LIVRO(AUX_ind_LIVRO).DESCRICAO_ESTAB      := retorna_nome_estabelecimento(REG.NNUMEESTAB);
                AUX_tab_LIVRO(AUX_ind_LIVRO).PROCEDIMENTO         := '';
                AUX_tab_LIVRO(AUX_ind_LIVRO).MATMED               := '';
                AUX_tab_LIVRO(AUX_ind_LIVRO).TAXA                 := '';
                AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_CONTABIL_COPART := copartmes.competencia_base_rn314;
                AUX_tab_LIVRO(AUX_ind_LIVRO).VALOR_BRUTO          := 0;
                AUX_tab_LIVRO(AUX_ind_LIVRO).GLOSATOTAL           := 0;
                AUX_tab_LIVRO(AUX_ind_LIVRO).TOTAL_PAGO           := 0;
                AUX_tab_LIVRO(AUX_ind_LIVRO).LIQUIDO              := 0;
                AUX_tab_LIVRO(AUX_ind_LIVRO).TOTAL_COPARTICIPACAO := copartmes.valor;
                AUX_tab_LIVRO(AUX_ind_LIVRO).MAIS_VALIA           := 0;
                AUX_tab_LIVRO(AUX_ind_LIVRO).MENOS_VALIA          := 0;
                AUX_tab_LIVRO(AUX_ind_LIVRO).NTXADEVCON           := 0;
                AUX_tab_LIVRO(AUX_ind_LIVRO).CODIGO_PLANO         := copartmes.receita;
                AUX_tab_LIVRO(AUX_ind_LIVRO).POOL_DE_RISCO        := REG.POOL_DE_RISCO;
                AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_CRIACAO         := SYSDATE;
                AUX_tab_LIVRO(AUX_ind_LIVRO).CONGENERE_TITU       := REG.CONGENERE_TITU;
                AUX_tab_LIVRO(AUX_ind_LIVRO).LOTES_RATEIO         := LOTES_RATEIO;
                AUX_tab_LIVRO(AUX_ind_LIVRO).NNUMELOTE            := reg_cr_hsslote.id_lote;
                AUX_tab_LIVRO(AUX_ind_LIVRO).COPART_MES           := P_COPART_MES;
                AUX_tab_LIVRO(AUX_ind_LIVRO).CIDADE_BENEF         := v_cidade_benef;
                AUX_tab_LIVRO(AUX_ind_LIVRO).CODIGO_TITULAR       := v_codigo_benef;
                AUX_tab_LIVRO(AUX_ind_LIVRO).NOME_TITULAR         := v_nome_benef;

                v_ccodicid_ := ' ';
                v_cdesccid_ := ' ';

                open cr_cid(reg.conta);
                loop
                  fetch cr_cid into v_ccodicid_;
                exit when cr_cid%notfound;
                  if (nvl(v_cdesccid_,' ') <> ' ') and (nvl(v_ccodicid_,' ') <> ' ') then
                    v_cdesccid_ := v_cdesccid_ || ',';
                  end if;
                  v_cdesccid_ := v_cdesccid_ || v_ccodicid_;
                end loop;
                close cr_cid;

                AUX_tab_LIVRO(AUX_ind_LIVRO).CODIGO_CID    := v_cdesccid_;

                AUX_ind_LIVRO                                     := AUX_ind_LIVRO + 1;

                if (aux_tab_livro is not null) and (aux_tab_livro.count > 9999) then
                  begin
                    forall i_registro in aux_tab_livro.first..aux_tab_livro.last
                      insert /*+ APPEND_VALUES */ into tmp_livroimpressao values aux_tab_livro(i_registro);
                  exception
                    when others then
                      raise_application_error(-20500,'Erro ao Inserir TMP_LIVROIMPRESSAO. '||sqlerrm);
                  end;
                  aux_tab_livro.delete;
                  aux_ind_livro := 1;
                  commit;
                end if;

                v_contacopart                 := reg.conta;

              end loop;
            end loop;
            close cr_mensalidade_conta;
          end if;

        end if; -- continua_filtro
      end loop;

    end loop;

    if p_copart_mes = 'S' then

      if (aux_tab_livro is not null) and (aux_tab_livro.count > 0) then
        begin
          forall i_registro in aux_tab_livro.first..aux_tab_livro.last
            insert /*+ APPEND_VALUES */ into tmp_livroimpressao values aux_tab_livro(i_registro);
        exception
          when others then
            raise_application_error(-20500,'Erro ao Inserir TMP_LIVROIMPRESSAO. '||sqlerrm);
        end;
        aux_tab_livro.delete;
        aux_ind_livro := 1;
        commit;
      end if;

      for reg in (select decode(nnumea550r,null,1,3) tipo, hsspaga.nnumepaga, hsspacon.nnumecont nnumecont
                  from hsspaga,hsspacon,hsscont,hsslote
                 where hsspaga.nnumepaga = hsspacon.nnumepaga
                   and hsspacon.nnumecont = hsscont.nnumecont
                   and hsscont.nnumelote = decode(id_lote,null,hsslote.nnumelote,id_lote)
                   and decode(v_cce__conf,'8',nvl(dinicpaga,dgerapaga),'9',dgerapaga,'10',dgerapaga) >= vDataInicio
                   and decode(v_cce__conf,'8',nvl(dinicpaga,dgerapaga),'9',dgerapaga,'10',dgerapaga) < vDataFinal + 1
                   and hsspaga.cflagpaga <> 'P'
                   and hsspaga.corigpaga <> 'D'
                   and hsscont.nnumelote = hsslote.nnumelote
                   and not exists (select 1
                                     from tmp_livroimpressao
                                    where conta = hsscont.nnumecont)
                 union all
                select 2 tipo, hsspaga.nnumepaga, hssgpaga.nnumeguia
                  from hsspaga,hssgpaga,hssguia
                 where hsspaga.nnumepaga = hssgpaga.nnumepaga
                   and hssgpaga.nnumeguia = hssguia.nnumeguia
                   and decode(v_cce__conf,'8',nvl(dinicpaga,dgerapaga),'9',dgerapaga,'10',dgerapaga) >= vDataInicio
                   and decode(v_cce__conf,'8',nvl(dinicpaga,dgerapaga),'9',dgerapaga,'10',dgerapaga) < vDataFinal + 1
                   and hsspaga.cflagpaga <> 'P'
                   and hsspaga.corigpaga <> 'D') loop

        for eventos in (SELECT 1 TIPOREG,
                               NNUMEUSUA  IDUSUA,
                               NNUMEPLAN  IDPLAN,
                               NNUMECONT  CONTA,
                               CTIPOCONT  TIPOCONTA,
                               DRECELOTE  DATA_AVISO,
                               TRUNC(DATA_LANCAMENTO) DATA_CONTABIL_LOTE,
                               DATENCONT  DATA_ATENDIMENTO,
                               TO_DATE(NULL)  DATA_PAGAMENTO,
                               TO_NUMBER(NULL) nnumeppre,
                               CCODIUSUA  COD_USUARIO,
                               CNOMEUSUA NOME_USUARIO,
                               C_CPFUSUA  CPF,
                               SUBSTR(GUIAS_POR_CONTA(NNUMECONT),1,30) GUIA,
                               NPROTLOTE  LOTE,
                               CCOMPLOTE  COMPETENCIA,
                               0 NNUMEPCON,
                               0 NNUMETAXA,
                               '' PROCEDIMENTO,
                               '' MATMED,
                               '' TAXA,
                               0 TOTAL_COPARTICIPACAO,
                               0 VALOR_BRUTO,
                               0 GLOSA_PROCEDIMENTO,
                               0 GLOSAS_TAXA,
                               0 GLOSA_MATMED,
                               0 TOTAL_PAGO,
                               INTEGRA_CTB_PLANO.RETORNA_BENEFICIARIO(DECODE(CBENETITU,'1','B','2','B','3',DECODE(BENEFICIARIO.FUN_USUARIO_HABITUAL(NNUMEUSUA,DCOMPLOTE,NLOCAPRES),'S','H','C'),'5','5','6','F')) BENEFICIARIO,
                               INTEGRA_CTB_PLANO.RETORNA_MODALIDADE(MODALIDADE) MODALIDADE,
                               INTEGRA_CTB_PLANO.RETORNA_LEI(LEI) LEI,
                               INTEGRA_CTB_PLANO.RETORNA_NATUREZA(NATUREZA) NATUREZA,
                               INTEGRA_CTB_PLANO.RETORNA_COBERTURA(COBERTURA) COBERTURA,
                               '' REDE,
                               '' TIPO_DESPESA,
                               '' ATO,
                               SUBSTR(CDESCLOTE,1,60) COMP_CONTAB,
                               CGLOSALOTE,
                               0 NNUMEGLOSA,
                               TO_NUMBER(NULL) IDPRES,
                               '' CGCPRES,
                               '' PRESTADOR,
                               CCODITITU CONTRATO,
                               NTITUUSUA,
                               CONGENERE_TITU,
                               NNUMEESTAB,
                               SUM(HONORARIOS*FATOR_REDE_PROPRIA(NNUMEPRES,CCOMPLOTE)) TOTAL,
                               '' CLASIFICACAO,
                               '' PLANO,
                               FUN_CONTRATO_POOL_DE_RISCO(NNUMETITU, DATA_LANCAMENTO) POOL_DE_RISCO,
                               CTPMNCPRE
                        FROM CTB_EC_2009
                       WHERE NNUMECONT = reg.nnumecont
                         AND 1 = reg.tipo
                         AND ((CGPAGLOTE <> 'T') or (CGPAGLOTE = 'T' and lotes_rateio = 'S'))
                       GROUP BY  NNUMEUSUA,
                                 NNUMEPLAN,
                                 NNUMECONT,
                                 CTIPOCONT,
                                 DRECELOTE,
                                 TRUNC(DATA_LANCAMENTO),
                                 DATENCONT,
                                 CCODIUSUA,
                                 CNOMEUSUA,
                                 C_CPFUSUA,
                                 SUBSTR(GUIAS_POR_CONTA(NNUMECONT),1,30),
                                 NPROTLOTE,
                                 CCOMPLOTE,
                                 INTEGRA_CTB_PLANO.RETORNA_BENEFICIARIO(DECODE(CBENETITU,'1','B','2','B','3',DECODE(BENEFICIARIO.FUN_USUARIO_HABITUAL(NNUMEUSUA,DCOMPLOTE,NLOCAPRES),'S','H','C'),'5','5','6','F')),
                                 INTEGRA_CTB_PLANO.RETORNA_MODALIDADE(MODALIDADE),
                                 INTEGRA_CTB_PLANO.RETORNA_LEI(LEI),
                                 INTEGRA_CTB_PLANO.RETORNA_NATUREZA(NATUREZA),
                                 INTEGRA_CTB_PLANO.RETORNA_COBERTURA(COBERTURA),
                                 CDESCLOTE,
                                 CGLOSALOTE,
                                 CCODITITU,
                                 NTITUUSUA,
                                 CONGENERE_TITU,
                                 NNUMEESTAB,
                                 FUN_CONTRATO_POOL_DE_RISCO(NNUMETITU, DATA_LANCAMENTO), CTPMNCPRE
                        UNION ALL
                        -- Trazer copart para contas de Ajius / Contas com valores cobrados, porém sem valores pagos
                        SELECT 1 TIPOREG,
                               ID_USUARIO  IDUSUA,
                               NNUMEPLAN   IDPLAN,
                               ID_CONTA    CONTA,
                               NULL  TIPOCONTA,
                               DATA_INICIAL  DATA_AVISO,
                               TRUNC(DATA_INICIAL) DATA_CONTABIL_LOTE,
                               DATA_CONTA  DATA_ATENDIMENTO,
                               TO_DATE(NULL) DATA_PAGAMENTO,
                               NULL nnumeppre,
                               RETORNA_CODIGO_USUARIO(ID_USUARIO)  COD_USUARIO,
                               RETORNA_NOME_USUARIO(ID_USUARIO) NOME_USUARIO,
                               RETORNA_CPF_USUARIO(ID_USUARIO)  CPF,
                               TO_CHAR(ID_GUIA) GUIA,
                               NULL  LOTE,
                               NULL  COMPETENCIA,
                               0 NNUMEPCON,
                               0 NNUMETAXA,
                               '' PROCEDIMENTO,
                               '' MATMED,
                               '' TAXA,
                               0 TOTAL_COPARTICIPACAO,
                               0 VALOR_BRUTO,
                               0 GLOSA_PROCEDIMENTO,
                               0 GLOSAS_TAXA,
                               0 GLOSA_MATMED,
                               0 TOTAL_PAGO,
                               INTEGRA_CTB_PLANO.RETORNA_BENEFICIARIO(DECODE(CBENETITU,'1','B','2','B','3','C','5','5','6','F','H','H')) BENEFICIARIO,
                               INTEGRA_CTB_PLANO.RETORNA_MODALIDADE(CMODAPLAN) MODALIDADE,
                               INTEGRA_CTB_PLANO.RETORNA_LEI(CLEI_PLAN) LEI,
                               INTEGRA_CTB_PLANO.RETORNA_NATUREZA(CNATUTITU) NATUREZA,
                               INTEGRA_CTB_PLANO.RETORNA_COBERTURA(CCOBEPLAN) COBERTURA,
                               INTEGRA_CTB_PLANO.RETORNA_REDE(REDE) REDE,
                               '' TIPO_DESPESA,
                               '' ATO,
                               '' COMP_CONTAB,
                               '' CGLOSALOTE,
                               0 NNUMEGLOSA,
                               id_prestador IDPRES,
                               RETORNA_CGC_PRESTADOR(ID_PRESTADOR) CGCPRES,
                               RETORNA_NOME_PRESTADOR(ID_PRESTADOR) PRESTADOR,
                               RETORNA_CODIGO_CONTRATO(NNUMETITU) CONTRATO,
                               ID_TITULAR,
                               NULL CONGENERE_TITU,
                               NULL NNUMEESTAB,
                               0 TOTAL,
                               PKG_PRESTADOR.RETORNA_CLASSIFICACAOPREST(id_prestador) CLASIFICACAO,
                               '' PLANO,
                               FUN_CONTRATO_POOL_DE_RISCO(NNUMETITU, DATA_INICIAL) POOL_DE_RISCO,
                               '' CTPMNCPRE
                          FROM CTB_CE_COMPOSICAO
                         WHERE ID_CONTA = reg.nnumecont
                           AND NNUMEPAGA = reg.nnumepaga
                           AND ((3 = reg.tipo) or
                               ((1 = reg.tipo) and not exists
                                (select 1 FROM CTB_EC_2009 WHERE NNUMECONT = reg.nnumecont)))

                        UNION ALL
                        SELECT 2 TIPOREG,
                               ID_USUARIO  IDUSUA,
                               NNUMEPLAN  IDPLAN,
                               NULL  CONTA,
                               NULL  TIPOCONTA,
                               DATA_INICIAL  DATA_AVISO,
                               TRUNC(DATA_INICIAL) DATA_CONTABIL_LOTE,
                               DATA_CONTA  DATA_ATENDIMENTO,
                               TO_DATE(NULL) DATA_PAGAMENTO,
                               NULL nnumeppre,
                               RETORNA_CODIGO_USUARIO(ID_USUARIO)  COD_USUARIO,
                               RETORNA_NOME_USUARIO(ID_USUARIO) NOME_USUARIO,
                               RETORNA_CPF_USUARIO(ID_USUARIO)  CPF,
                               TO_CHAR(ID_GUIA) GUIA,
                               NULL  LOTE,
                               NULL  COMPETENCIA,
                               0 NNUMEPCON,
                               0 NNUMETAXA,
                               '' PROCEDIMENTO,
                               '' MATMED,
                               '' TAXA,
                               0 TOTAL_COPARTICIPACAO,
                               0 VALOR_BRUTO,
                               0 GLOSA_PROCEDIMENTO,
                               0 GLOSAS_TAXA,
                               0 GLOSA_MATMED,
                               0 TOTAL_PAGO,
                               INTEGRA_CTB_PLANO.RETORNA_BENEFICIARIO(DECODE(CBENETITU,'1','B','2','B','3','C','5','5','6','F','H','H')) BENEFICIARIO,
                               INTEGRA_CTB_PLANO.RETORNA_MODALIDADE(CMODAPLAN) MODALIDADE,
                               INTEGRA_CTB_PLANO.RETORNA_LEI(CLEI_PLAN) LEI,
                               INTEGRA_CTB_PLANO.RETORNA_NATUREZA(CNATUTITU) NATUREZA,
                               INTEGRA_CTB_PLANO.RETORNA_COBERTURA(CCOBEPLAN) COBERTURA,
                               INTEGRA_CTB_PLANO.RETORNA_REDE(REDE) REDE,
                               '' TIPO_DESPESA,
                               '' ATO,
                               '' COMP_CONTAB,
                               '' CGLOSALOTE,
                               0 NNUMEGLOSA,
                               id_prestador IDPRES,
                               RETORNA_CGC_PRESTADOR(ID_PRESTADOR) CGCPRES,
                               RETORNA_NOME_PRESTADOR(ID_PRESTADOR) PRESTADOR,
                               RETORNA_CODIGO_CONTRATO(NNUMETITU) CONTRATO,
                               ID_TITULAR,
                               NULL CONGENERE_TITU,
                               NULL NNUMEESTAB,
                               0 TOTAL,
                               PKG_PRESTADOR.RETORNA_CLASSIFICACAOPREST(id_prestador) CLASIFICACAO,
                               '' PLANO,
                               FUN_CONTRATO_POOL_DE_RISCO(NNUMETITU, DATA_INICIAL) POOL_DE_RISCO,
                               '' CTPMNCPRE
                           FROM CTB_CE_COMPOSICAO
                          WHERE ID_GUIA = reg.nnumecont
                            AND NNUMEPAGA = reg.nnumepaga
                            AND 2 = reg.tipo) loop

          continua_filtro := 'S';

          v_valor        := 0;
          v_tipo_despesa := '';
          v_receita      := '';

          -- filtros fora do SQL
          if length(idcongenere) > 0 then
            if eventos.CONGENERE_TITU is null then
              continua_filtro := 'N';
            else
              open cr_temp(eventos.CONGENERE_TITU);
              fetch cr_temp into v_id_congenere;
              if cr_temp%notfound then
                continua_filtro := 'N';
              end if;
              close cr_temp;
            end if;
          end if;

          open cr_verifica_copart(reg.tipo, reg.nnumecont, reg.nnumepaga, nvl(eventos.ctpmncpre,'O'));
          fetch cr_verifica_copart into v_tipo_despesa, v_competencia_base_rn314, v_valor, v_receita;
          close cr_verifica_copart;

          AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_COMP_ATEND_LOTE := CompAtendimento;

          if continua_filtro = 'S' then

            if eventos.idplan > 0 then
              RegPlan := Retorna_Registro_Plano(eventos.idplan);
            end if;

            CgcCpfPres := nvl(eventos.CGCPRES,pkg_prestador.retorna_cpfPrestador(eventos.IDPRES));

            AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_AVISO           := eventos.DATA_AVISO;
            AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_ATENDIMENTO     := eventos.DATA_ATENDIMENTO;
            AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_PAGAMENTO       := '';
            AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_VENCIMENTO      := '';

            SELECT MAX(CNUMEPPRE) INTO AUX_tab_LIVRO(AUX_ind_LIVRO).NUMERO_RPA FROM FINPPRE WHERE NNUMEPPRE = eventos.nnumeppre;

            AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_CONTABIL_LOTE   := eventos.DATA_CONTABIL_LOTE;
            AUX_tab_LIVRO(AUX_ind_LIVRO).COD_USUARIO          := eventos.COD_USUARIO;
            AUX_tab_LIVRO(AUX_ind_LIVRO).NOME_USUARIO         := eventos.NOME_USUARIO;
            AUX_tab_LIVRO(AUX_ind_LIVRO).REGISTROPLANO        := RegPlan;
            AUX_tab_LIVRO(AUX_ind_LIVRO).CPF                  := eventos.CPF;
            AUX_tab_LIVRO(AUX_ind_LIVRO).CONTA                := eventos.CONTA;
            AUX_tab_LIVRO(AUX_ind_LIVRO).GUIA                 := eventos.GUIA;
            AUX_tab_LIVRO(AUX_ind_LIVRO).LOTE                 := eventos.LOTE;
            AUX_tab_LIVRO(AUX_ind_LIVRO).COMPETENCIA          := NVL(eventos.COMPETENCIA,Competencia);
            AUX_tab_LIVRO(AUX_ind_LIVRO).PROCEDIMENTO         := eventos.PROCEDIMENTO;
            AUX_tab_LIVRO(AUX_ind_LIVRO).MATMED               := eventos.MATMED;
            AUX_tab_LIVRO(AUX_ind_LIVRO).TAXA                 := eventos.NNUMETAXA;

            AUX_tab_LIVRO(AUX_ind_LIVRO).TOTAL_COPARTICIPACAO := v_valor;
            AUX_tab_LIVRO(AUX_ind_LIVRO).MAIS_VALIA           := 0;
            AUX_tab_LIVRO(AUX_ind_LIVRO).MENOS_VALIA          := 0;
            AUX_tab_LIVRO(AUX_ind_LIVRO).NTXADEVCON           := 0;

            AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_CONTABIL_COPART := v_competencia_base_rn314;

            AUX_tab_LIVRO(AUX_ind_LIVRO).VALOR_BRUTO          := 0;
            AUX_tab_LIVRO(AUX_ind_LIVRO).GLOSATOTAL           := 0;
            AUX_tab_LIVRO(AUX_ind_LIVRO).TOTAL_PAGO           := 0;
            AUX_tab_LIVRO(AUX_ind_LIVRO).LIQUIDO              := 0;
            AUX_tab_LIVRO(AUX_ind_LIVRO).BENEFICIARIO         := eventos.BENEFICIARIO;
            AUX_tab_LIVRO(AUX_ind_LIVRO).MODALIDADE           := eventos.MODALIDADE;
            AUX_tab_LIVRO(AUX_ind_LIVRO).LEI                  := eventos.LEI;
            AUX_tab_LIVRO(AUX_ind_LIVRO).NATUREZA             := eventos.NATUREZA;
            AUX_tab_LIVRO(AUX_ind_LIVRO).COBERTURA            := eventos.COBERTURA;
            AUX_tab_LIVRO(AUX_ind_LIVRO).REDE                 := eventos.REDE;
            AUX_tab_LIVRO(AUX_ind_LIVRO).TIPO_DESPESA         := INTEGRA_CTB_PLANO.RETORNA_TIPO_DESPESA(v_TIPO_DESPESA);
            AUX_tab_LIVRO(AUX_ind_LIVRO).ATO                  := eventos.ATO;
            AUX_tab_LIVRO(AUX_ind_LIVRO).COMP_CONTAB          := eventos.COMP_CONTAB;
            AUX_tab_LIVRO(AUX_ind_LIVRO).PRESTADOR            := eventos.PRESTADOR;
            AUX_tab_LIVRO(AUX_ind_LIVRO).CGCCNPFPRES          := CgcCpfPres;
            AUX_tab_LIVRO(AUX_ind_LIVRO).CONTRATO             := eventos.CONTRATO;
            AUX_tab_LIVRO(AUX_ind_LIVRO).CLASSIFICACAO        := eventos.CLASIFICACAO;
            AUX_tab_LIVRO(AUX_ind_LIVRO).CODIGO_PLANO         := v_RECEITA;
            AUX_tab_LIVRO(AUX_ind_LIVRO).ESTABELECIMENTO      := eventos.NNUMEESTAB;
            AUX_tab_LIVRO(AUX_ind_LIVRO).DESCRICAO_ESTAB      := retorna_nome_estabelecimento(eventos.NNUMEESTAB);
            AUX_tab_LIVRO(AUX_ind_LIVRO).POOL_DE_RISCO        := eventos.POOL_DE_RISCO;
            AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_CRIACAO         := SYSDATE;
            AUX_tab_LIVRO(AUX_ind_LIVRO).CONGENERE_TITU       := eventos.CONGENERE_TITU;
            AUX_tab_LIVRO(AUX_ind_LIVRO).LOTES_RATEIO         := LOTES_RATEIO;
            AUX_tab_LIVRO(AUX_ind_LIVRO).NNUMELOTE            := id_lote;
            AUX_tab_LIVRO(AUX_ind_LIVRO).COPART_MES           := P_COPART_MES;

            v_cidade_benef := null;
            v_codigo_benef := null;
            v_nome_benef   := null;
            if eventos.ntituusua > 0 then
              open cr_dados_titular(eventos.ntituusua);
              fetch cr_dados_titular into v_cidade_benef,v_codigo_benef,v_nome_benef;
              close cr_dados_titular;
            end if;

            AUX_tab_LIVRO(AUX_ind_LIVRO).CIDADE_BENEF         := v_cidade_benef;
            AUX_tab_LIVRO(AUX_ind_LIVRO).CODIGO_TITULAR       := v_codigo_benef;
            AUX_tab_LIVRO(AUX_ind_LIVRO).NOME_TITULAR         := v_nome_benef;

            v_ccodicid_ := ' ';
            v_cdesccid_ := ' ';

            open cr_cid(eventos.conta);
            loop
              fetch cr_cid into v_ccodicid_;
            exit when cr_cid%notfound;
              if (nvl(v_cdesccid_,' ') <> ' ') and (nvl(v_ccodicid_,' ') <> ' ') then
                v_cdesccid_ := v_cdesccid_ || ',';
              end if;
              v_cdesccid_ := v_cdesccid_ || v_ccodicid_;
            end loop;
            close cr_cid;

            AUX_tab_LIVRO(AUX_ind_LIVRO).CODIGO_CID    := v_cdesccid_;

            AUX_ind_LIVRO                                     := AUX_ind_LIVRO + 1;

            if (aux_tab_livro is not null) and (aux_tab_livro.count > 9999) then
               begin
                forall i_registro in aux_tab_livro.first..aux_tab_livro.last
                  insert /*+ APPEND_VALUES */ into tmp_livroimpressao values aux_tab_livro(i_registro);
              exception
                when others then
                  raise_application_error(-20500,'Erro ao Inserir TMP_LIVROIMPRESSAO. '||sqlerrm);
              end;
              aux_tab_livro.delete;
              aux_ind_livro := 1;
              commit;
            end if;

          end if; -- continua_filtro
        end loop;

      end loop;

      if (aux_tab_livro is not null) and (aux_tab_livro.count > 9999) then
        begin
          --
          forall i_registro in aux_tab_livro.first..aux_tab_livro.last
            insert /*+ APPEND_VALUES */ into tmp_livroimpressao values aux_tab_livro(i_registro);
        exception
          when others then
            raise_application_error(-20500,'Erro ao Inserir TMP_LIVROIMPRESSAO. '||sqlerrm);
        end;
        aux_tab_livro.delete;
        aux_ind_livro := 1;
        commit;
      end if;
    end if;

    if p_naoCobrado = 'S' then
      for reg in (select hsslote.nnumelote,
                         hsspcon.nnumecont,
                         hsspcon.ccodipmed,
                         cnomepmed,
                         ccatelote,
                         drecelote,
                         datencont,
                         last_day(to_date('01/' || ccomplote ,'DD/MM/YYYY')) data_contabil_lote,
                         hssusua.ccodiusua,
                         hssusua.cnomeusua,
                         retorna_registro_plano(hssplan.nnumeplan) registroplano,
                         c_cpfusua,
                         substr(guias_por_conta(hsspcon.nnumecont),1,30) guia,
                         nprotlote,
                         ccomplote,
                         decode(ctipopmed,'<','MATMED','>','MATMED','') matmed,
                         integra_ctb_plano.retorna_beneficiario(decode(cbenetitu,'1','B','2','B','3',decode(beneficiario.fun_usuario_habitual(hssusua.nnumeusua,HSSLOTE.DCOMPLOTE,hsscont.nlocapres),'S','H','C'),'5','5','6','F')) beneficiario,
                         integra_ctb_plano.retorna_modalidade(cmodaplan) modalidade,
                         integra_ctb_plano.retorna_lei(clei_plan) lei,
                         integra_ctb_plano.retorna_natureza(cnatutitu) natureza,
                         integra_ctb_plano.retorna_cobertura(ccobeplan) cobertura,
                         integra_ctb_plano.retorna_rede(decode(cgpaglote,'R','R',credepres)) rede,
                         substr(cdesclote,1,60) comp_contab,
                         cnomepres,
                         nvl(ccgc_pres,ccpf_pres) cgc,
                         ccodititu,
                         hssusua.ntituusua,
                         pkg_prestador.retorna_classificacaoprest(finpres.nnumepres) clasificacao,
                         hsslote.nnumeestab,
                         fun_contrato_pool_de_risco(hssusua.nnumetitu,decode(ccomplote,to_char(drecelote,'MM/YYYY'),drecelote,last_day(to_date('01/' || ccomplote,'DD/MM/YYYY')))) pool_de_risco,
                         hsstitu.nnumeconge,
                         nfranpcon copart,
                         sum(nvl(nciruhono,0) + nvl(naneshono,0) + nvl(nprimhono,0) + nvl(nseguhono,0) + nvl(nterchono,0) + nvl(nquarhono,0) +
                         nvl(ninsthono,0) + nvl(ncuoppcon,0) + nvl(nvfilpcon,0) + nvl(nsalapcon,0) + nvl(nauxahono,0)) valor,
                         fun_retorna_tipo_despesa_livro(finpres.credepres,hsscont.cambucont,hssconf.dsip_conf,hsslote.ccomplote,ctipopmed,hsscont.csip_cont) tipo_despesa,
                         fun_retorna_ato_livro(hssconf.catocconf,hsspcon.catoipcon,hsscont.nsolipres,hsscont.nnumepres) ato
                    from hsslote,hsscont,hsspcon,hssusua,hsstitu,hssplan,finpres,hsspmed,hssconf
                   where ccomplote = competencia
                     and (dcomplote >= vDataInicio and dcomplote <= vDataFinal)
                     and hsslote.nnumelote = decode(id_lote,null,hsslote.nnumelote,id_lote)
                     and nvl(cprovlote,'S') = 'S'
                     and ccatelote = decode(CompAtendimento,null,ccatelote,CompAtendimento)
                     and ((cgpaglote <> 'T') or (cgpaglote = 'T' and lotes_rateio = 'S'))
                     and exists (select hsslote.nnumeestab
                                   from table(explode(',',decode(id_estabelecimento,null,hsslote.nnumeestab,id_estabelecimento)))
                                  where column_value = hsslote.nnumeestab
                                union all
                                 select 1 from sfpestab
                                 having count(*) = 0)
                     and hsslote.nnumelote = hsscont.nnumelote
                     and hsscont.nnumecont = hsspcon.nnumecont
                     and nfranpcon > 0
                     and not exists (select nnumepcon
                                       from fincpre
                                      where nnumepcon = hsspcon.nnumepcon)
                     and hsscont.nnumeusua = hssusua.nnumeusua
                     and hssusua.nnumetitu = hsstitu.nnumetitu
                     and hssusua.nnumeplan = hssplan.nnumeplan
                     and hsscont.nnumepres = finpres.nnumepres
                     and hsspcon.ccodipmed = hsspmed.ccodipmed
                   group by hsslote.nnumelote,
                            hsspcon.nnumecont,
                            hsspcon.ccodipmed,
                            cnomepmed,
                            ccatelote,
                            drecelote,
                            datencont,
                            last_day(to_date('01/' || ccomplote ,'DD/MM/YYYY')),
                            hssusua.ccodiusua,
                            hssusua.cnomeusua,
                            retorna_registro_plano(hssplan.nnumeplan),
                            c_cpfusua,
                            substr(guias_por_conta(hsspcon.nnumecont),1,30),
                            nprotlote,
                            ccomplote,
                            decode(ctipopmed,'<','MATMED','>','MATMED',''),
                            integra_ctb_plano.retorna_beneficiario(decode(cbenetitu,'1','B','2','B','3',decode(beneficiario.fun_usuario_habitual(hssusua.nnumeusua,HSSLOTE.DCOMPLOTE,hsscont.nlocapres),'S','H','C'),'5','5','6','F')),
                            integra_ctb_plano.retorna_modalidade(cmodaplan),
                            integra_ctb_plano.retorna_lei(clei_plan),
                            integra_ctb_plano.retorna_natureza(cnatutitu),
                            integra_ctb_plano.retorna_cobertura(ccobeplan),
                            integra_ctb_plano.retorna_rede(decode(cgpaglote,'R','R',credepres)),
                            substr(cdesclote,1,60),
                            cnomepres,
                            nvl(ccgc_pres,ccpf_pres),
                            ccodititu,
                            hssusua.ntituusua,
                            pkg_prestador.retorna_classificacaoprest(finpres.nnumepres),
                            hsslote.nnumeestab,
                            fun_contrato_pool_de_risco(hssusua.nnumetitu,decode(ccomplote,to_char(drecelote,'MM/YYYY'),drecelote,last_day(to_date('01/' || ccomplote,'DD/MM/YYYY')))),
                            hsstitu.nnumeconge,
                            nfranpcon,
                            fun_retorna_tipo_despesa_livro(finpres.credepres,hsscont.cambucont,hssconf.dsip_conf,hsslote.ccomplote,ctipopmed,hsscont.csip_cont),
                            fun_retorna_ato_livro(hssconf.catocconf,hsspcon.catoipcon,hsscont.nsolipres,hsscont.nnumepres)
                  having sum(nvl(nciruhono,0) + nvl(naneshono,0) + nvl(nprimhono,0) + nvl(nseguhono,0) + nvl(nterchono,0) + nvl(nquarhono,0) +
                             nvl(ninsthono,0) + nvl(ncuoppcon,0) + nvl(nvfilpcon,0) + nvl(nsalapcon,0) + nvl(nauxahono,0)) = 0
                   order by hsslote.nnumelote,hsspcon.nnumecont,cnomepmed) loop

        continua_filtro := 'S';

        -- filtros fora do SQL
        if length(idcongenere) > 0 then
          if reg.nnumeconge is null then
            continua_filtro := 'N';
          else
            open cr_temp(reg.nnumeconge);
            fetch cr_temp into v_id_congenere;
            if cr_temp%notfound then
              continua_filtro := 'N';
            end if;
            close cr_temp;
          end if;
        end if;

        if continua_filtro = 'S' then

          AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_COMP_ATEND_LOTE := reg.ccatelote;
          AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_AVISO           := reg.drecelote;
          AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_ATENDIMENTO     := reg.datencont;
          AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_PAGAMENTO       := '';
          AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_VENCIMENTO      := '';
          AUX_tab_LIVRO(AUX_ind_LIVRO).NUMERO_RPA           := '';
          AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_CONTABIL_LOTE   := reg.data_contabil_lote;
          AUX_tab_LIVRO(AUX_ind_LIVRO).COD_USUARIO          := reg.ccodiusua;
          AUX_tab_LIVRO(AUX_ind_LIVRO).NOME_USUARIO         := reg.cnomeusua;
          AUX_tab_LIVRO(AUX_ind_LIVRO).REGISTROPLANO        := reg.registroplano;
          AUX_tab_LIVRO(AUX_ind_LIVRO).CPF                  := reg.c_cpfusua;
          AUX_tab_LIVRO(AUX_ind_LIVRO).CONTA                := reg.nnumecont;
          AUX_tab_LIVRO(AUX_ind_LIVRO).GUIA                 := reg.guia;
          AUX_tab_LIVRO(AUX_ind_LIVRO).LOTE                 := reg.nprotlote;
          AUX_tab_LIVRO(AUX_ind_LIVRO).COMPETENCIA          := NVL(reg.ccomplote,Competencia);
          AUX_tab_LIVRO(AUX_ind_LIVRO).PROCEDIMENTO         := reg.ccodipmed;
          AUX_tab_LIVRO(AUX_ind_LIVRO).MATMED               := reg.MATMED;
          AUX_tab_LIVRO(AUX_ind_LIVRO).TAXA                 := '';
          AUX_tab_LIVRO(AUX_ind_LIVRO).TOTAL_COPARTICIPACAO := reg.copart;
          AUX_tab_LIVRO(AUX_ind_LIVRO).MAIS_VALIA           := 0;
          AUX_tab_LIVRO(AUX_ind_LIVRO).MENOS_VALIA          := 0;
          AUX_tab_LIVRO(AUX_ind_LIVRO).NTXADEVCON           := 0;
          AUX_tab_LIVRO(AUX_ind_LIVRO).VALOR_BRUTO          := 0;
          AUX_tab_LIVRO(AUX_ind_LIVRO).GLOSATOTAL           := 0;
          AUX_tab_LIVRO(AUX_ind_LIVRO).TOTAL_PAGO           := 0;
          AUX_tab_LIVRO(AUX_ind_LIVRO).LIQUIDO              := 0;
          AUX_tab_LIVRO(AUX_ind_LIVRO).BENEFICIARIO         := reg.beneficiario;
          AUX_tab_LIVRO(AUX_ind_LIVRO).MODALIDADE           := reg.modalidade;
          AUX_tab_LIVRO(AUX_ind_LIVRO).LEI                  := reg.lei;
          AUX_tab_LIVRO(AUX_ind_LIVRO).NATUREZA             := reg.natureza;
          AUX_tab_LIVRO(AUX_ind_LIVRO).COBERTURA            := reg.cobertura;
          AUX_tab_LIVRO(AUX_ind_LIVRO).REDE                 := reg.rede;
          AUX_tab_LIVRO(AUX_ind_LIVRO).TIPO_DESPESA         := reg.tipo_despesa;
          AUX_tab_LIVRO(AUX_ind_LIVRO).ATO                  := reg.ato;
          AUX_tab_LIVRO(AUX_ind_LIVRO).COMP_CONTAB          := reg.comp_contab;
          AUX_tab_LIVRO(AUX_ind_LIVRO).PRESTADOR            := reg.cnomepres;
          AUX_tab_LIVRO(AUX_ind_LIVRO).CGCCNPFPRES          := reg.cgc;
          AUX_tab_LIVRO(AUX_ind_LIVRO).CONTRATO             := reg.ccodititu;
          AUX_tab_LIVRO(AUX_ind_LIVRO).CLASSIFICACAO        := reg.clasificacao;
          AUX_tab_LIVRO(AUX_ind_LIVRO).ESTABELECIMENTO      := reg.nnumeestab;
          AUX_tab_LIVRO(AUX_ind_LIVRO).DESCRICAO_ESTAB      := retorna_nome_estabelecimento(reg.nnumeestab);
          AUX_tab_LIVRO(AUX_ind_LIVRO).POOL_DE_RISCO        := reg.pool_de_risco;
          AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_CRIACAO         := sysdate;
          AUX_tab_LIVRO(AUX_ind_LIVRO).NNUMELOTE            := reg.nnumelote;
          AUX_tab_LIVRO(AUX_ind_LIVRO).COPART_MES           := p_copart_mes;
          AUX_tab_LIVRO(AUX_ind_LIVRO).CONGENERE_TITU       := reg.nnumeconge;
          AUX_tab_LIVRO(AUX_ind_LIVRO).LOTES_RATEIO         := lotes_rateio;

          v_cidade_benef := null;
          v_codigo_benef := null;
          v_nome_benef   := null;
          if reg.ntituusua > 0 then
            open cr_dados_titular(reg.ntituusua);
            fetch cr_dados_titular into v_cidade_benef,v_codigo_benef,v_nome_benef;
            close cr_dados_titular;
          end if;

          AUX_tab_LIVRO(AUX_ind_LIVRO).CIDADE_BENEF         := v_cidade_benef;
          AUX_tab_LIVRO(AUX_ind_LIVRO).CODIGO_TITULAR       := v_codigo_benef;
          AUX_tab_LIVRO(AUX_ind_LIVRO).NOME_TITULAR         := v_nome_benef;

          v_ccodicid_ := ' ';
          v_cdesccid_ := ' ';

          open cr_cid(reg.nnumecont);
          loop
            fetch cr_cid into v_ccodicid_;
          exit when cr_cid%notfound;
            if (nvl(v_cdesccid_,' ') <> ' ') and (nvl(v_ccodicid_,' ') <> ' ') then
              v_cdesccid_ := v_cdesccid_ || ',';
            end if;
            v_cdesccid_ := v_cdesccid_ || v_ccodicid_;
          end loop;
          close cr_cid;

          AUX_tab_LIVRO(AUX_ind_LIVRO).CODIGO_CID    := v_cdesccid_;

          AUX_ind_LIVRO                                     := AUX_ind_LIVRO + 1;

          open cr_mensalidade_conta(reg.nnumecont);
          loop
            fetch cr_mensalidade_conta into v_mensalidade;
            exit when cr_mensalidade_conta%notfound;
            for plano in (select competencia_base_rn314, valor,
                                 retorna_codigo_contabil(integra_ctb_plano.conta_contabil_mensalidade(ce.cbenetitu,ce.clei_plan,ce.cmodaplan,
                                                                                                      ce.cnatutitu,ce.ccobeplan,ce.rede,ce.tipo_despesa,
                                                                                                      ce.nnumetitu,ce.nnumepaga,3,ce.sequencia,ce.id,
                                                                                                      ce.tipo_pessoa,ce.valor,ce.despesa,hsspaga.dpagapaga,
                                                                                                      ce.data_credito,to_date('01/'||Competencia,'DD/MM/YYYY'),
                                                                                                      null,null,'N',ce.ato,null)) receita
                           from ctb_ce_composicao ce, hsspaga
                          where valor <> 0
                            and id_conta = reg.nnumecont
                            and ce.nnumepaga = v_mensalidade
                            and ce.nnumepaga = hsspaga.nnumepaga) loop
              AUX_tab_LIVRO(AUX_ind_LIVRO).DATA_CONTABIL_COPART := plano.competencia_base_rn314;
              AUX_tab_LIVRO(AUX_ind_LIVRO).CODIGO_PLANO         := plano.receita;
            end loop;
          end loop;
          close cr_mensalidade_conta;
        end if;
      end loop;
    end if;

    if (aux_tab_livro is not null) and (aux_tab_livro.count > 0) then
      begin
        forall i_registro in aux_tab_livro.first..aux_tab_livro.last
          insert /*+ APPEND_VALUES */ into tmp_livroimpressao values aux_tab_livro(i_registro);
      exception
        when others then
          raise_application_error(-20500,'Erro ao Inserir TMP_LIVROIMPRESSAO. '||sqlerrm);
      end;
      aux_tab_livro.delete;
      aux_ind_livro := 1;
      commit;
    end if;

  end stp_livroimpressao;

  procedure stp_populaImp_Temp (p_competencia        in varchar2,
                                p_plano              in number,
                                p_idcongenere        in varchar2,
                                p_lotes_rateio       in varchar2,
                                p_totalReg           out number,
                                p_id_lote            in number    default null,
                                p_id_estabelecimento in varchar2  default null,
                                p_compatendimento    in varchar2  default null,
                                p_copart_mes         in varchar2  default 'N',
                                p_naoCobrado         in varchar2  default 'N',
                                pDataInicio          in date      default null,
                                pDataFinal           in date      default null) as
    v_tamanho number;

    cursor cr_totalReg is
      select count(*)
        from tmp_livroimpressao;

  begin
    open cr_totalReg;
    fetch cr_totalReg into v_tamanho;
    close cr_totalReg;

    if v_tamanho > 0 then
      delete tmp_livroimpressao;
    end if;

    pkg_reg_auxiliares.stp_livroimpressao(p_competencia,
                                          p_plano,
                                          p_idcongenere,
                                          p_lotes_rateio,
                                          p_id_lote,
                                          p_id_estabelecimento,
                                          p_compatendimento,
                                          p_copart_mes,
                                          p_naoCobrado,
                                          pDataInicio,
                                          pDataFinal);

    open cr_totalReg;
    fetch cr_totalReg into v_tamanho;
    close cr_totalReg;

    p_totalReg := v_tamanho;
  end stp_populaImp_Temp;

  function Fun_processaLivro (p_regInicio  in number   default null,
                              p_regFinal   in number   default null,
                              p_tipo       in varchar2 default 'A') return clob as
    v_livro    clob;
    v_tipo     hssconf.ctopeconf%type;
    v_ato      varchar2(200);
    v_tamanho  number;
    v_reg_oper varchar2(100);

    cursor cr_config is
      select ctopeconf
        from hssconf;

    cursor cr_impressaotmp is
      select *
        from (select rownum id, tab.*
                from (select *
                        from tmp_livroimpressao
                       order by lote, competencia, conta, guia, procedimento) tab
               where rownum <= nvl(p_regfinal,v_tamanho)) tab
       where id >= nvl(p_reginicio,1);

    cursor cr_impressaotmp_Agrupado is
      select *
        from (select rownum id, tab.*
                from (select prestador,cpf,data_aviso,data_pagamento,competencia,
                             sum(liquido) liquido,sum(valor_bruto) valor_bruto
                        from tmp_livroimpressao
                       group by prestador,cpf,data_aviso,data_pagamento,competencia
                       order by competencia) tab
               where rownum <= nvl(p_regfinal,v_tamanho)) tab
       where id >= nvl(p_reginicio,1);

    cursor cr_totalReg is
      select count(*)
        from tmp_livroimpressao;

  begin
    open cr_totalReg;
    fetch cr_totalReg into v_tamanho;
    close cr_totalReg;

    open cr_config;
    fetch cr_config into v_tipo;
    close cr_config;

    v_livro := ' ';   -- clob precisa ser iniciado para uso do "append";

    if p_tipo = 'A' then
      for reg in cr_impressaoTmp loop
        v_reg_oper := '';

        if v_tipo = 'C' then
          v_ato := reg.ATO || ';';
        else
          v_ato := '';
        end if;

        v_reg_oper := registro_ans_operadora_repasse(retorna_id_usuario(reg.COD_USUARIO));

        --Campo do cpf_CNPJ contratante vai preencher uma coluna na stp_livroimpressao

        dbms_lob.append(v_livro,reg.LOTE                       || ';' ||
                                reg.COMPETENCIA                || ';' ||
                                reg.DATA_AVISO                 || ';' ||
                                reg.DATA_CONTABIL_LOTE         || ';' ||
                                reg.DATA_CONTABIL_COPART       || ';' ||
                                reg.CONTA                      || ';' ||
                                reg.GUIA                       || ';' ||
                                '5-Recibo pagamento prestador' || ';' ||
                                reg.NUMERO_RPA                 || ';' ||
                                reg.DATA_ATENDIMENTO           || ';' ||
                                reg.DATA_VENCIMENTO            || ';' ||
                                reg.DATA_PAGAMENTO             || ';' ||
                                reg.DATA_REALIZADO             || ';' ||
                                reg.PROCEDIMENTO               || ';' ||
                                reg.CODIGO_CID                 || ';' ||
                                reg.VALOR_BRUTO                || ';' ||
                                reg.GLOSATOTAL                 || ';' ||
                                reg.LIQUIDO                    || ';' ||
                                reg.TOTAL_COPARTICIPACAO       || ';' ||
                                reg.MAIS_VALIA                 || ';' ||
                                reg.MENOS_VALIA                || ';' ||
                                reg.PRESTADOR                  || ';' ||
                                reg.CGCCNPFPRES                || ';' ||
                                reg.CLASSIFICACAO              || ';' ||
                                reg.CONTRATO                   || ';' ||
                                reg.CODIGO_TITULAR             || ';' ||
                                reg.NOME_TITULAR               || ';' ||
                                reg.CIDADE_BENEF               || ';' ||
                                reg.COD_USUARIO                || ';' ||
                                reg.NOME_USUARIO               || ';' ||
                                reg.REGISTROPLANO              || ';' ||
                                reg.CPF                        || ';' ||
                                reg.BENEFICIARIO               || ';' ||
                                reg.MODALIDADE                 || ';' ||
                                reg.LEI                        || ';' ||
                                reg.NATUREZA                   || ';' ||
                                reg.COBERTURA                  || ';' ||
                                reg.REDE                       || ';' ||
                                reg.TIPO_DESPESA               || ';' ||
                                reg.CODIGO_PLANO               || ';' ||
                                reg.NCOCOPLANO                 || ';' ||
                                reg.POOL_DE_RISCO              || ';' ||
                                v_reg_oper                     || ';' ||
                                reg.cpf_cnpj_contr             || ';' ||
                                reg.CAEPF_CEI                  || ';' ||
                                reg.ORIGEM_REGISTRO            || ';' ||
                                reg.CONTA_TAXA_INTERCAMBIO     || ';' ||
                                reg.VALOR_TAXA_INTERCAMBIO     || ';' ||
                                reg.NRTAXPLANO                 || ';' ||
                                reg.NTXADEVCON                 || ';' ||
                                reg.DESCRICAO_ESTAB            || ';' ||
                                v_ato                          || chr(13));

      end loop;
    elsif p_tipo = 'S' then
      for reg in cr_impressaoTmp loop
        dbms_lob.append(v_livro,reg.PRESTADOR                  || ';' ||
                                reg.CPF                        || ';' ||
                                reg.DATA_AVISO                 || ';' ||
                                reg.DATA_PAGAMENTO             || ';' ||
                                reg.LIQUIDO                    || ';' ||
                                reg.VALOR_BRUTO                || ';' ||
                                reg.COMPETENCIA                || chr(13));
      end loop;
    end if;

    return trim(v_livro);
  end Fun_processaLivro;

  function Fun_livroimpressaoCompetencia (idcongenere        in  varchar2,
                                          lotes_rateio       in  varchar2,
                                          id_lote            in  number default null,
                                          id_estabelecimento in  varchar2 default null,
                                          CompAtendimento    in  varchar2) return typ_tb_livro2 pipelined as
    v_dadImp   typ_livro2;
    Glosa      number;

    RegPlan         varchar2(30);
    CgcCpfPres      varchar2(20);
    continua_filtro varchar2(01);

    v_id_congenere       number;
    v_id_Estabelecimento number;
    vigencia_plano       number;

    v_id_pcon            number;
    v_recurso_glosa      varchar2(1);

    cursor cr_temp (p_congenere in number) is
      SELECT NNUMECONGE FROM HSSCONGE
       WHERE NNUMECONGE = p_congenere
         AND EXISTS (SELECT * FROM TABLE(EXPLODE(',',idcongenere))
                      WHERE COLUMN_VALUE = HSSCONGE.NNUMECONGE);

    cursor cr_estab (p_Estabelecimento in number) is
      SELECT SFPESTAB.NNUMEESTAB FROM SFPESTAB
       WHERE SFPESTAB.NNUMEESTAB = p_Estabelecimento
         AND EXISTS (SELECT * FROM TABLE(EXPLODE(',',id_estabelecimento))
                      WHERE COLUMN_VALUE = SFPESTAB.NNUMEESTAB);

    cursor cr_vigencia is
      SELECT NNUMEAPLAN FROM CTBAPLAN
       WHERE DVIGEAPLAN <= '01/'||CompAtendimento
      ORDER BY DVIGEAPLAN DESC;
  begin
    open cr_vigencia;
    fetch cr_vigencia into vigencia_plano;
    close cr_vigencia;

    v_id_pcon := 0;

    v_recurso_glosa := nvl(Parametro_String('CTB_REC_GLOSAS'),'G');

    for reg in (SELECT 1 TIPOREG,
                         NNUMEUSUA  IDUSUA,
                         NNUMEPLAN  IDPLAN,
                         CTB_EC_2009.NNUMECONT  CONTA,
                         CTIPOCONT  TIPOCONTA,
                         CTB_EC_2009.DRECELOTE  DATA_AVISO,
                         TRUNC(DATA_LANCAMENTO) DATA_CONTABIL_LOTE,
                         DATENCONT  DATA_ATENDIMENTO,
                         DPAGAPPRE  DATA_PAGAMENTO,
                         nnumeppre,
                         CCODIUSUA  COD_USUARIO,
                         CNOMEUSUA NOME_USUARIO,
                         C_CPFUSUA  CPF,
                         SUBSTR(GUIAS_POR_CONTA(CTB_EC_2009.NNUMECONT),1,30) GUIA,
                         CTB_EC_2009.NPROTLOTE  LOTE,
                         CTB_EC_2009.CCOMPLOTE  COMPETENCIA,
                         NNUMEPCON,
                         NNUMETAXA,
                         CCODIPMED PROCEDIMENTO,
                         DECODE(CTIPOPMED,'<','MATMED','>','MATMED','') MATMED,
                         DECODE(CTIPOPMED,'=','TAXA','') TAXA,
                         0 TOTAL_COPARTICIPACAO,
                         0 VALOR_BRUTO,
                         0 GLOSA_PROCEDIMENTO,
                         0 GLOSAS_TAXA,
                         0 GLOSA_MATMED,
                         0 TOTAL_PAGO,
                         INTEGRA_CTB_PLANO.RETORNA_BENEFICIARIO(DECODE(CBENETITU,'1','B','2','B','3',DECODE(BENEFICIARIO.FUN_USUARIO_HABITUAL(NNUMEUSUA,HSSLOTE.DCOMPLOTE,CTB_EC_2009.NLOCAPRES),'S','H','C'),'5','5','6','F')) BENEFICIARIO,
                         INTEGRA_CTB_PLANO.RETORNA_MODALIDADE(MODALIDADE) MODALIDADE,
                         INTEGRA_CTB_PLANO.RETORNA_LEI(LEI) LEI,
                         INTEGRA_CTB_PLANO.RETORNA_NATUREZA(NATUREZA) NATUREZA,
                         INTEGRA_CTB_PLANO.RETORNA_COBERTURA(COBERTURA) COBERTURA,
                         INTEGRA_CTB_PLANO.RETORNA_REDE(DECODE(CTB_EC_2009.CGPAGLOTE,'R','R',REDE)) REDE,
                         INTEGRA_CTB_PLANO.RETORNA_TIPO_DESPESA(TIPO_DESPESA) TIPO_DESPESA,
                         INTEGRA_CTB_PLANO.RETORNA_ATO(ATO_COOPERATIVO) ATO,
                         SUBSTR(CTB_EC_2009.CDESCLOTE,1,60) COMP_CONTAB,
                         CTB_EC_2009.CGLOSALOTE,
                         NNUMEGLOSA,
                         CTB_EC_2009.NNUMEPRES IDPRES,
                         CCGC_PRES CGCPRES,
                         CNOMEPRES PRESTADOR,
                         CCODITITU CONTRATO,
                         RETORNA_CODIGO_USUARIO(NTITUUSUA) CODIGO_TITULAR,
                         NOME_TITULAR_FAMILIA(NTITUUSUA) NOME_TITULAR,
                         CONGENERE_TITU,
                         CTB_EC_2009.NNUMEESTAB,
                         SUM(HONORARIOS*FATOR_REDE_PROPRIA(CTB_EC_2009.NNUMEPRES,CTB_EC_2009.CCOMPLOTE)) TOTAL,
                         PKG_PRESTADOR.RETORNA_CLASSIFICACAOPREST(CTB_EC_2009.NNUMEPRES) CLASIFICACAO,
                         INTEGRA_CTB_PLANO.RETORNA_CODIGO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO),
                                                                  MODALIDADE, REDE, LEI, NATUREZA, COBERTURA, TIPO_DESPESA,
                                                                  DECODE(CTPMNCPRE,'G','OG','J','PJ',nvl(CTPMNCPRE,'D')),
                                                                  CTIPOCONT,null,ATO_COOPERATIVO) PLANO
                  FROM CTB_EC_2009, HSSLOTE
                 WHERE CTB_EC_2009.CCATELOTE = CompAtendimento
                   AND ((CTIPOCONT IN ('G','A') AND (NNUMEGLOSA IS NULL OR CTB_EC_2009.CGLOSALOTE IN ('2','3','5','7'))) OR (CTIPOCONT <> 'G' AND CTIPOCONT <> 'A'))
                   AND NVL(CTB_EC_2009.CPROVLOTE,'S') = 'S' AND CCTB_CONGE = 'S'
                   AND ((CTB_EC_2009.CGPAGLOTE <> 'T') or (CTB_EC_2009.CGPAGLOTE = 'T' and lotes_rateio = 'S'))
                   AND CTB_EC_2009.NNUMELOTE = HSSLOTE.NNUMELOTE
                   AND CTB_EC_2009.NNUMELOTE  = NVL(id_lote,CTB_EC_2009.NNUMELOTE) -- Filtro de lote especifico
                 GROUP BY  NNUMEUSUA,
                           NNUMEPLAN,
                           CTB_EC_2009.NNUMECONT,
                           CTIPOCONT,
                           CTB_EC_2009.DRECELOTE,
                           TRUNC(DATA_LANCAMENTO),
                           DATENCONT,
                           DPAGAPPRE,
                           nnumeppre,
                           CCODIUSUA,
                           CNOMEUSUA,
                           C_CPFUSUA,
                           SUBSTR(GUIAS_POR_CONTA(CTB_EC_2009.NNUMECONT),1,30),
                           CTB_EC_2009.NPROTLOTE,
                           CTB_EC_2009.CCOMPLOTE,
                           NNUMEPCON,
                           NNUMETAXA,
                           CCODIPMED,
                           DECODE(CTIPOPMED,'<','MATMED','>','MATMED',''),
                           DECODE(CTIPOPMED,'=','TAXA',''),
                           INTEGRA_CTB_PLANO.RETORNA_BENEFICIARIO(DECODE(CBENETITU,'1','B','2','B','3',DECODE(BENEFICIARIO.FUN_USUARIO_HABITUAL(NNUMEUSUA,HSSLOTE.DCOMPLOTE,CTB_EC_2009.NLOCAPRES),'S','H','C'),'5','5','6','F')),
                           INTEGRA_CTB_PLANO.RETORNA_MODALIDADE(MODALIDADE),
                           INTEGRA_CTB_PLANO.RETORNA_LEI(LEI),
                           INTEGRA_CTB_PLANO.RETORNA_NATUREZA(NATUREZA),
                           INTEGRA_CTB_PLANO.RETORNA_COBERTURA(COBERTURA),
                           INTEGRA_CTB_PLANO.RETORNA_REDE(DECODE(CTB_EC_2009.CGPAGLOTE,'R','R',REDE)),
                           INTEGRA_CTB_PLANO.RETORNA_TIPO_DESPESA(TIPO_DESPESA),
                           INTEGRA_CTB_PLANO.RETORNA_ATO(ATO_COOPERATIVO),
                           CTB_EC_2009.CDESCLOTE,
                           CTB_EC_2009.CGLOSALOTE,
                           NNUMEGLOSA,
                           CTB_EC_2009.NNUMEPRES,
                           CCGC_PRES,
                           CNOMEPRES,
                           CCODITITU,
                           RETORNA_CODIGO_USUARIO(NTITUUSUA),
                           NOME_TITULAR_FAMILIA(NTITUUSUA),
                           CONGENERE_TITU,
                           CTB_EC_2009.NNUMEESTAB,
                           PKG_PRESTADOR.RETORNA_CLASSIFICACAOPREST(CTB_EC_2009.NNUMEPRES),
                           INTEGRA_CTB_PLANO.RETORNA_CODIGO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO),
                                                                    MODALIDADE, REDE, LEI, NATUREZA, COBERTURA, TIPO_DESPESA,
                                                                    DECODE(CTPMNCPRE,'G','OG','J','PJ',nvl(CTPMNCPRE,'D')),
                                                                    CTIPOCONT,null,ATO_COOPERATIVO)
                 UNION ALL
                 SELECT 2,
                       NNUMEUSUA  IDUSUA,
                       NNUMEPLAN  IDPLAN,
                       CTB_EC_GLOSADO_2009.NNUMECONT  CONTA,
                       CTIPOCONT  TIPOCONTA,
                       CTB_EC_GLOSADO_2009.DRECELOTE  DATA_AVISO,
                       TRUNC(DATA_LANCAMENTO) DATA_CONTABIL_LOTE,
                       DATENCONT  DATA_ATENDIMENTO,
                       null       DATA_PAGAMENTO,
                       to_number(null) NNUMEPPRE,
                       CCODIUSUA  COD_USUARIO,
                       CNOMEUSUA NOME_USUARIO,
                       C_CPFUSUA  CPF,
                       SUBSTR(GUIAS_POR_CONTA(CTB_EC_GLOSADO_2009.NNUMECONT),1,30) GUIA,
                       CTB_EC_GLOSADO_2009.NPROTLOTE  LOTE,
                       CTB_EC_GLOSADO_2009.CCOMPLOTE  COMPETENCIA,
                       NNUMEPCON,
                       NNUMETAXA,
                       CCODIPMED PROCEDIMENTO,
                       DECODE(CTIPOPMED,'<','MATMED','>','MATMED','') MATMED,
                       DECODE(CTIPOPMED,'=','TAXA','') TAXA,
                       0 TOTAL_COPARTICIPACAO,
                       0 VALOR_BRUTO,
                       SUM(DECODE(CTIPOPMED,'<',0,'>',0,'=',0,HONORARIOS)) GLOSA_PROCEDIMENTO,
                       SUM(DECODE(CTIPOPMED,'=',HONORARIOS,0)) GLOSAS_TAXA,
                       SUM(DECODE(CTIPOPMED,'<',HONORARIOS,'>',HONORARIOS,0)) GLOSA_MATMED,
                       SUM(0) TOTAL_PAGO,
                       INTEGRA_CTB_PLANO.RETORNA_BENEFICIARIO(DECODE(CBENETITU,'1','B','2','B','3',DECODE(BENEFICIARIO.FUN_USUARIO_HABITUAL(NNUMEUSUA,HSSLOTE.DCOMPLOTE,CTB_EC_GLOSADO_2009.NLOCAPRES),'S','H','C'),'5','5','6','F')) BENEFICIARIO,
                       INTEGRA_CTB_PLANO.RETORNA_MODALIDADE(MODALIDADE) MODALIDADE,
                       INTEGRA_CTB_PLANO.RETORNA_LEI(LEI) LEI,
                       INTEGRA_CTB_PLANO.RETORNA_NATUREZA(NATUREZA) NATUREZA,
                       INTEGRA_CTB_PLANO.RETORNA_COBERTURA(COBERTURA) COBERTURA,
                       INTEGRA_CTB_PLANO.RETORNA_REDE(DECODE(CTB_EC_GLOSADO_2009.CGPAGLOTE,'R','R',REDE)) REDE,
                       INTEGRA_CTB_PLANO.RETORNA_TIPO_DESPESA(TIPO_DESPESA) TIPO_DESPESA,
                       INTEGRA_CTB_PLANO.RETORNA_ATO(ATO) ATO,
                       SUBSTR(CTB_EC_GLOSADO_2009.CDESCLOTE,1,60) COMP_CONTAB,
                       CTB_EC_GLOSADO_2009.CGLOSALOTE,
                       NNUMEGLOSA,
                       CTB_EC_GLOSADO_2009.NNUMEPRES IDPRES,
                       CCGC_PRES CGCPRES,
                       CNOMEPRES PRESTADOR,
                       CCODITITU CONTRATO,
                       RETORNA_CODIGO_USUARIO(NTITUUSUA) CODIGO_TITULAR,
                       NOME_TITULAR_FAMILIA(NTITUUSUA) NOME_TITULAR,
                       CTB_EC_GLOSADO_2009.NNUMECONGE,
                       CTB_EC_GLOSADO_2009.NNUMEESTAB,
                       SUM(0) TOTAL,
                       PKG_PRESTADOR.RETORNA_CLASSIFICACAOPREST(CTB_EC_GLOSADO_2009.NNUMEPRES) CLASIFICACAO,
                       INTEGRA_CTB_PLANO.RETORNA_CODIGO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO),
                                                                MODALIDADE, REDE, LEI, NATUREZA, COBERTURA, TIPO_DESPESA,DECODE(ID_PACOTE,NULL,'G','GP'),
                                                                CTIPOCONT,null,ATO) PLANO
                  FROM CTB_EC_GLOSADO_2009, HSSLOTE
                 WHERE CTB_EC_GLOSADO_2009.CCATELOTE = CompAtendimento
                   AND ((CTB_EC_GLOSADO_2009.CGPAGLOTE <> 'T') or (CTB_EC_GLOSADO_2009.CGPAGLOTE = 'T' and lotes_rateio = 'S'))
                   AND NVL(CTB_EC_GLOSADO_2009.CPROVLOTE,'S') = 'S' AND CCTB_CONGE = 'S'
                   AND CTB_EC_GLOSADO_2009.NNUMELOTE = NVL(id_lote,CTB_EC_GLOSADO_2009.NNUMELOTE) --Filtro de lote especifico
                   AND CTB_EC_GLOSADO_2009.NNUMELOTE = HSSLOTE.NNUMELOTE
                   AND CTIPOCONT <> 'G' --Nao carrego contas que sao recurso de glosa pelo fato de contabilizarem o liquido
                 GROUP BY
                       NNUMEUSUA,
                       NNUMEPLAN,
                       CTB_EC_GLOSADO_2009.NNUMECONT,
                       CTIPOCONT,
                       CTB_EC_GLOSADO_2009.DRECELOTE,
                       TRUNC(DATA_LANCAMENTO),
                       DATENCONT,
                       CCODIUSUA,
                       CNOMEUSUA,
                       C_CPFUSUA,
                       SUBSTR(GUIAS_POR_CONTA(CTB_EC_GLOSADO_2009.NNUMECONT),1,30) ,
                       CTB_EC_GLOSADO_2009.NPROTLOTE,
                       CTB_EC_GLOSADO_2009.CCOMPLOTE,
                       NNUMEPCON,
                       NNUMETAXA,
                       ATO,
                       CCODIPMED,
                       DECODE(CTIPOPMED,'<','MATMED','>','MATMED','') ,
                       DECODE(CTIPOPMED,'=','TAXA','') ,
                       INTEGRA_CTB_PLANO.RETORNA_BENEFICIARIO(DECODE(CBENETITU,'1','B','2','B','3',DECODE(BENEFICIARIO.FUN_USUARIO_HABITUAL(NNUMEUSUA,HSSLOTE.DCOMPLOTE,CTB_EC_GLOSADO_2009.NLOCAPRES),'S','H','C'),'5','5','6','F')) ,
                       INTEGRA_CTB_PLANO.RETORNA_MODALIDADE(MODALIDADE) ,
                       INTEGRA_CTB_PLANO.RETORNA_LEI(LEI) ,
                       INTEGRA_CTB_PLANO.RETORNA_NATUREZA(NATUREZA) ,
                       INTEGRA_CTB_PLANO.RETORNA_COBERTURA(COBERTURA) ,
                       INTEGRA_CTB_PLANO.RETORNA_REDE(DECODE(CTB_EC_GLOSADO_2009.CGPAGLOTE,'R','R',REDE)) ,
                       INTEGRA_CTB_PLANO.RETORNA_TIPO_DESPESA(TIPO_DESPESA) ,
                       CTB_EC_GLOSADO_2009.CDESCLOTE,
                       CTB_EC_GLOSADO_2009.CGLOSALOTE,
                       NNUMEGLOSA,
                       CTB_EC_GLOSADO_2009.NNUMEPRES,
                       CCGC_PRES,
                       CNOMEPRES,
                       CCODITITU,
                       RETORNA_CODIGO_USUARIO(NTITUUSUA) ,
                       NOME_TITULAR_FAMILIA(NTITUUSUA) ,
                       CTB_EC_GLOSADO_2009.NNUMECONGE,
                       CTB_EC_GLOSADO_2009.NNUMEESTAB,
                       PKG_PRESTADOR.RETORNA_CLASSIFICACAOPREST(CTB_EC_GLOSADO_2009.NNUMEPRES),
                       INTEGRA_CTB_PLANO.RETORNA_CODIGO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO),
                                                                MODALIDADE, REDE, LEI, NATUREZA, COBERTURA, TIPO_DESPESA,DECODE(ID_PACOTE,NULL,'G','GP'),
                                                                CTIPOCONT,null,ATO)
                ORDER BY CONTA,NNUMEPCON) loop
      Glosa := 0;
      continua_filtro := 'S';

      -- filtros fora do SQL
      if length(idcongenere) > 0 then
        if reg.CONGENERE_TITU is null then
          continua_filtro := 'N';
        else
          open cr_temp(reg.CONGENERE_TITU);
          fetch cr_temp into v_id_congenere;
          if cr_temp%notfound then
            continua_filtro := 'N';
          end if;
          close cr_temp;
        end if;
      end if;

      if length(id_estabelecimento) > 0 then
        if reg.NNUMEESTAB is null then
          continua_filtro := 'N';
        else
          open cr_estab(reg.NNUMEESTAB);
          fetch cr_estab into v_id_Estabelecimento;
          if cr_estab%notfound then
            continua_filtro := 'N';
          end if;
          close cr_estab;
        end if;
      end if;

      v_dadImp.DATA_COMP_ATEND_LOTE := CompAtendimento;

      if continua_filtro = 'S' then
        if reg.tiporeg = 1 then
          if (Reg.NNUMEGLOSA is null) or (Reg.NNUMEGLOSA > 0 and reg.CGLOSALOTE not in ('2','3','4','5','7') ) then
            if reg.nnumepcon > 0 then
              if (reg.nnumepcon <> v_id_pcon) then
                select sum(nvl(nfranpcon,0)) into reg.TOTAL_COPARTICIPACAO from hsspcon
                 where nnumepcon = reg.nnumepcon;
                v_id_pcon := reg.nnumepcon;
              else
                reg.TOTAL_COPARTICIPACAO := 0;
              end if;
            elsif reg.nnumetaxa > 0 then
                select sum(nvl(nfrantcon,0)) into reg.TOTAL_COPARTICIPACAO from hsstcon
                 where nnumecont = reg.conta;
            elsif (REG.MATMED = 'MATMED') then
                select sum(nvl(NFRMMCONT,0)) into reg.TOTAL_COPARTICIPACAO from hsscont
                 where nnumecont = reg.conta;

                if reg.TOTAL_COPARTICIPACAO = 0 then
                    select sum(nuvalmcon) + sum(ntvalmcon) into reg.TOTAL_COPARTICIPACAO
                      from hssmcon
                     where nnumecont = reg.conta;
                  end if;
                end if;
              end if;

          if Reg.NNUMEGLOSA > 0 then
            if FATOR_REDE_PROPRIA(reg.IDPRES,REG.COMPETENCIA) = 1 then -- não busco glosa da rede própria, pois a contabilização é feita pelo líquido
              if reg.nnumepcon > 0 then
                Glosa := total_glosas_id(reg.nnumeglosa);
              elsif reg.nnumetaxa > 0 then
                Glosa := total_glosas_id(reg.nnumeglosa);
              elsif (reg.MATMED = 'MATMED') then
                Glosa := total_glosas_id(reg.nnumeglosa);
              end if;
            else
              Glosa := 0;
            end if;
          end if;

          if reg.CGLOSALOTE not in ('2','3','4','5','7') and (reg.TIPOCONTA <> 'G') then
            reg.VALOR_BRUTO := reg.TOTAL + Glosa;
          elsif (reg.TIPOCONTA <> 'G') then
            reg.VALOR_BRUTO := reg.TOTAL;
          elsif (reg.TIPOCONTA = 'G') and (v_recurso_glosa = 'D') then
            -- Se contabilizo o recurso de glosa na conta de DESPESA entao demonstro na coluna de valor bruto com valor positivo
            reg.VALOR_BRUTO := reg.TOTAL;
          elsif (reg.TIPOCONTA = 'G') and (v_recurso_glosa = 'G') then
            -- Se contabilizo o recurso de glosa na conta de GLOSA entao demonstro na coluna de Glosa com valor negativo
            if (FATOR_REDE_PROPRIA(reg.IDPRES,REG.COMPETENCIA) = 1) then -- não busco glosa da rede própria, pois a contabilização é feita pelo líquido
              if reg.nnumepcon > 0 then
                reg.GLOSA_PROCEDIMENTO := (reg.TOTAL * -1);
              elsif reg.nnumetaxa > 0 then
                reg.GLOSAS_TAXA := (reg.TOTAL * -1);
              elsif (reg.MATMED = 'MATMED') then
                reg.GLOSA_MATMED := (reg.TOTAL * -1);
              end if;
            else
              reg.GLOSA_PROCEDIMENTO := 0;
              reg.GLOSAS_TAXA := 0;
              reg.GLOSA_MATMED := 0;
            end if;

            reg.VALOR_BRUTO := 0;

          end if;

        elsif reg.TIPOREG = 2 then
          if FATOR_REDE_PROPRIA(reg.IDPRES,REG.COMPETENCIA) = 1 then -- não busco glosa da rede própria, pois a contabilização é feita pelo líquido
            if reg.CGLOSALOTE not in ('2','3','4','5','7') then
              reg.VALOR_BRUTO := reg.GLOSA_PROCEDIMENTO + reg.GLOSAS_TAXA + reg.GLOSA_MATMED;
            end if;
          else
            reg.GLOSA_PROCEDIMENTO := 0;
            reg.GLOSAS_TAXA := 0;
            reg.GLOSA_MATMED := 0;
          end if;
        end if;

        if reg.idplan > 0 then
          RegPlan := Retorna_Registro_Plano(reg.idplan);
        end if;

        CgcCpfPres := nvl(reg.CGCPRES,pkg_prestador.retorna_cpfPrestador(reg.IDPRES));

        v_dadImp.TIPO_REGISTRO        := REG.TIPOREG;
        v_dadImp.DATA_AVISO           := REG.DATA_AVISO;
        v_dadImp.DATA_ATENDIMENTO     := REG.DATA_ATENDIMENTO;
        v_dadImp.DATA_PAGAMENTO       := REG.DATA_PAGAMENTO;

        SELECT MAX(CNUMEPPRE) INTO v_dadImp.NUMERO_RPA FROM FINPPRE WHERE NNUMEPPRE = reg.nnumeppre;

        v_dadImp.DATA_CONTABIL_LOTE   := REG.DATA_CONTABIL_LOTE;
        v_dadImp.COD_USUARIO          := REG.COD_USUARIO;
        v_dadImp.NOME_USUARIO         := REG.NOME_USUARIO;
        v_dadImp.REGISTROPLANO        := RegPlan;
        v_dadImp.CPF                  := REG.CPF;
        v_dadImp.CONTA                := REG.CONTA;
        v_dadImp.GUIA                 := REG.GUIA;
        v_dadImp.LOTE                 := REG.LOTE;
        v_dadImp.COMPETENCIA          := REG.COMPETENCIA;
        v_dadImp.PROCEDIMENTO         := REG.PROCEDIMENTO;
        v_dadImp.MATMED               := REG.MATMED;
        v_dadImp.TAXA                 := REG.NNUMETAXA;
        v_dadImp.TOTAL_COPARTICIPACAO := REG.TOTAL_COPARTICIPACAO;

        if REG.TOTAL_COPARTICIPACAO > 0 then
          select min(competencia_base_rn314) into v_dadImp.DATA_CONTABIL_COPART from ctb_ce_composicao
           where id_conta = reg.conta;
        end if;

        v_dadImp.VALOR_BRUTO          := REG.VALOR_BRUTO;
        v_dadImp.GLOSA_PROCEDIMENTO   := REG.GLOSA_PROCEDIMENTO;
        v_dadImp.GLOSAS_TAXA          := REG.GLOSAS_TAXA;
        v_dadImp.GLOSA_MATMED         := REG.GLOSA_MATMED;
        v_dadImp.GLOSATOTAL           := nvl(REG.GLOSA_PROCEDIMENTO,0) + nvl(REG.GLOSAS_TAXA,0) + nvl(REG.GLOSA_MATMED,0);
        v_dadImp.TOTAL_PAGO           := REG.TOTAL;
        v_dadImp.LIQUIDO              := NVL(REG.VALOR_BRUTO,0) - nvl(REG.GLOSA_PROCEDIMENTO,0) - nvl(REG.GLOSAS_TAXA,0) - nvl(REG.GLOSA_MATMED,0);
        v_dadImp.BENEFICIARIO         := REG.BENEFICIARIO;
        v_dadImp.MODALIDADE           := REG.MODALIDADE;
        v_dadImp.LEI                  := REG.LEI;
        v_dadImp.NATUREZA             := REG.NATUREZA;
        v_dadImp.COBERTURA            := REG.COBERTURA;
        v_dadImp.REDE                 := REG.REDE;
        v_dadImp.TIPO_DESPESA         := REG.TIPO_DESPESA;
        v_dadImp.ATO                  := REG.ATO;
        v_dadImp.COMP_CONTAB          := REG.COMP_CONTAB;
        v_dadImp.PRESTADOR            := REG.PRESTADOR;
        v_dadImp.CGCCNPFPRES          := CgcCpfPres;
        v_dadImp.CONTRATO             := REG.CONTRATO;
        v_dadImp.CODIGO_TITULAR       := REG.CODIGO_TITULAR;
        v_dadImp.NOME_TITULAR         := REG.NOME_TITULAR;
        v_dadImp.IDCONGENERE_CONTRATO := REG.CONGENERE_TITU;
        v_dadImp.CLASSIFICACAO        := REG.CLASIFICACAO;
        v_dadImp.CODIGO_PLANO         := REG.PLANO;
        v_dadImp.ESTABELECIMENTO      := REG.NNUMEESTAB;

        pipe row (v_dadImp);
      end if; -- continua_filtro
    end loop;
  end Fun_livroimpressaoCompetencia;

  function Fun_detalhaato     (competencia     in     varchar2,
                               contrato        in     number default null) return type_tb_ato pipelined as
    v_dadImp  type_ato;

    id_mensalidade number;
    atop           number;
    atoa           number;
    atonc          number;
    dacp           number;
    daca           number;
    danc           number;
    pacp           number;
    paca           number;
    pacn           number;
    taxaadm        number;
    valorpacon     number;
    numeronota     number;
    numerorps      number;
    emissaonf      date;


    cursor cr_valida_dados (v_id number, data_cancelamento date, data_inativacao date) is
      select distinct ec.nnumepaga from ctb_ce_composicao ec
       where ec.nnumepaga = v_id
         and ec.sequencia = 9
         and (data_cancelamento is null or data_cancelamento >= data_inicial)
         and (data_inativacao is null or data_inativacao >= data_inicial)
         and to_char(ec.competencia_base_rn314,'MM/YYYY') = competencia;

    cursor cr_busca_vl_ato (v_id number) is
      select nvl(sum(nvl(nacoppacon,0)),0),
             nvl(sum(nvl(nacoapacon,0)),0),
             nvl(sum(nvl(naconpacon,0)),0),
             nvl(sum(nvl(ndacppacon,0)),0),
             nvl(sum(nvl(ndacapacon,0)),0),
             nvl(sum(nvl(ndancpacon,0)),0),
             nvl(sum(nvl(nacp_pacon,0)),0),
             nvl(sum(nvl(naca_pacon,0)),0),
             nvl(sum(nvl(nanc_pacon,0)),0),
             nvl(sum(nvl(ntaxapacon,0)),0),
             nvl(sum(nvl(nvalopacon,0)),0)
        from hsspacon
      where hsspacon.nnumepaga = v_id;

    cursor cr_busca_nf (v_id number) is
      select nnotanotaf, nrps_notaf, demisnotaf
        from hssnotaf
      where hssnotaf.nnumenotaf = v_id;

  begin
    --Problema com Aditivo pois este pode usar a contabilização baseada na dinicdadpg e duspg.
    --Terei que repensar no filtro da data a fim de conseguir buscar as mensalidades pela data correta

    for reg in (select ctb_ce.nnumepaga,
                       ctb_ce.nvencpaga,
                       ctb_ce.ndesppaga,
                       ctb_ce.dcancpaga,
                       ctb_ce.dinatpaga,
                       ctb_ce.titular,
                       ctb_ce.dvencpaga,
                       ctb_ce.ndocupaga,
                       ctb_ce.crazaconge,
                       ctb_ce.nnumenotaf,
                       ctb_ce.ccodititu
                  from ctb_ce
                where (to_char(dgerapaga,'MM/YYYY') = competencia or to_char(dinicpaga,'MM/YYYY') = competencia)
                  and ctb_ce.cmodaplan = '2'
                  and ctb_ce.cctb_conge = 'S'
                  and ctb_ce.cctb_lopg = 'S'
                  and ctb_ce.cflagpaga <> 'P'
                  and ctb_ce.corigpaga not in ('D')
                  and ctb_ce.nnumepsaud is not null
                  and decode(contrato,null,1,ctb_ce.nnumetitu) = decode(contrato,null,1,contrato)
                ) loop

      open cr_valida_dados(reg.nnumepaga, reg.dcancpaga, reg.dinatpaga);
      fetch cr_valida_dados into id_mensalidade;
      if cr_valida_dados%found then
        v_dadImp.nnumepaga           := reg.nnumepaga;
        v_dadImp.ndocupaga           := reg.ndocupaga;
        v_dadImp.dvencpaga           := reg.dvencpaga;
        v_dadImp.titular             := reg.titular;
        v_dadImp.crazaconge          := reg.crazaconge;

        open cr_busca_nf(reg.nnumenotaf);
        fetch cr_busca_nf into numeronota,numerorps,emissaonf;
        close cr_busca_nf;

        v_dadImp.nnotanotaf       := numeronota;
        v_dadImp.nrps_notaf       := numerorps;
        v_dadImp.demisnotaf       := emissaonf;

        open cr_busca_vl_ato(reg.nnumepaga);
        fetch cr_busca_vl_ato into atop,atoa,atonc,dacp,daca,danc,pacp,paca,pacn,taxaadm,valorpacon;
        close cr_busca_vl_ato;

        v_dadImp.nvencpaga        := reg.nvencpaga;
        v_dadImp.ndesppaga        := reg.ndesppaga - taxaadm;
        v_dadImp.nacoppacon       := atop;
        v_dadImp.nacoapacon       := atoa;
        v_dadImp.naconpacon       := atonc;
        v_dadImp.ndacppacon       := dacp;
        v_dadImp.ndacapacon       := daca;
        v_dadImp.ndancpacon       := danc;
        v_dadImp.nacp_pacon       := pacp;
        v_dadImp.naca_pacon       := paca;
        v_dadImp.nanc_pacon       := pacn;
        v_dadImp.ntaxapacon       := taxaadm;

        if (pacp + paca + pacn) > (atop + atoa + atonc) then
          v_dadImp.ganho       := 0;
          v_dadImp.perda       := (pacp + paca + pacn) - (atop + atoa + atonc);
        elsif (pacp + paca + pacn) < (atop + atoa + atonc) then
          v_dadImp.ganho       := (atop + atoa + atonc) - (pacp + paca + pacn);
          v_dadImp.perda       := 0;
        else
          v_dadImp.ganho       := 0;
          v_dadImp.perda       := 0;
        end if;

        v_dadImp.calcdif :=  valorpacon - taxaadm - atop - atoa - atonc;
        v_dadImp.codigocont := reg.ccodititu;

        pipe row (v_dadImp);
      end if;
      close cr_valida_dados;

    end loop;

  end Fun_detalhaato;

  function fun_retorna_tipo_despesa_livro(p_credepres in varchar2,
                                          p_cambucont in varchar2,
                                          p_dsip_conf in date,
                                          p_ccomplote in varchar2,
                                          p_ctipopmed in varchar2,
                                          p_csip_cont in varchar2) return varchar2 as

    v_retorno varchar2(50);

  begin
    v_retorno := integra_ctb_plano.fun_retorna_tipo_despesa(p_credepres,p_cambucont,p_dsip_conf,p_ccomplote,p_ctipopmed,p_csip_cont);
    v_retorno := integra_ctb_plano.retorna_tipo_despesa(v_retorno);

    return v_retorno;
  end fun_retorna_tipo_despesa_livro;

  function fun_retorna_ato_livro(p_AtoConf in varchar2,p_Catoipcon in varchar2,p_IdSolicitante in number,p_idExecutante in number) return varchar2 is

    v_retorno       varchar2(50);
    v_TipoSolic     finpres.ccredpres%type;
    v_redeSolic     finpres.credepres%type;
    v_CpfCnpjSolic  finpres.ccgc_pres%type;
    v_GrupoSolic    finpres.cgruppres%type;
    v_TipoExec      finpres.ccredpres%type;
    v_redeExec      finpres.credepres%type;
    v_CpfCnpjExec   finpres.ccgc_pres%type;
    v_GrupoExec     finpres.cgruppres%type;
    v_catocconf     hssconf.catocconf%type;

    cursor cr_tipoPrestador(p_id in number) is
      select ccredpres Credenciamento,
             credepres Rede,
             ccgc_pres cpfcnpj,
             cgruppres grupo
        from finpres
       where nnumepres = p_id;

  begin
    open cr_tipoPrestador(p_IdSolicitante);
    fetch cr_tipoPrestador into v_TipoSolic,v_redeSolic,v_CpfCnpjSolic,v_GrupoSolic;
    close cr_tipoPrestador;

    open cr_tipoPrestador(p_idExecutante);
    fetch cr_tipoPrestador into v_TipoExec,v_redeExec,v_CpfCnpjExec,v_GrupoExec;
    close cr_tipoPrestador;

    v_retorno := integra_ctb_plano.fun_retorna_ato(p_AtoConf,p_Catoipcon,v_TipoExec,v_redeExec,'P',v_TipoSolic,v_redeSolic,v_CpfCnpjExec,v_GrupoExec,'N');

    v_retorno := integra_ctb_plano.retorna_ato(v_retorno);

    return v_retorno;
  end fun_retorna_ato_livro;

  function fun_retorna_ctb_ec_2009 (p_competencias in varchar2 default null, p_Quadro in varchar2 default null) return typ_tb_eventos_conhecidos_imp pipelined as
    v_dados              typ_eventos_conhecidos_imp;
    v_FormaContabRecurso varchar2(1);
    v_competencias       varchar2(30);
    v_cce__conf          hssconf.cce__conf%type;
  begin
    v_FormaContabRecurso := nvl(Parametro_String('CTB_REC_GLOSAS'),'G');
    v_competencias       := removecaracteresinvalidos(p_competencias,'/');

    if p_Quadro = '0' then
      for reg in (SELECT CNOMEPRES,CPESSPRES, NNUMEPRES, CCGC_PRES,
                         DECODE(CGPAGLOTE,'R',INTEGRA_CTB_PLANO.RETORNA_PLANO_REEMBOLSO('01/' || CCOMPLOTE),
                                              INTEGRA_CTB.RETORNA_PLANO_PRESTADOR(NNUMEPRES,NNUMECPPRE,'01/' || CCOMPLOTE,TIPO_CONTAPRESTADOR)) PLANO_PRESTADOR,
                         INTEGRA_CTB_PLANO.RETORNA_CODIGO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO), MODALIDADE, REDE, LEI, NATUREZA, COBERTURA, TIPO_DESPESA, DECODE(CTPMNCPRE,'G','OG','J','PJ',nvl(CTPMNCPRE,'D')), CTIPOCONT, TO_DATE('01/'||CCOMPLOTE,'DD/MM/YYYY'),ATO_COOPERATIVO, NNUMECONT) CODIGO_DESPESA,
                         INTEGRA_CTB_PLANO.RETORNA_DESCRICAO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO), MODALIDADE, REDE, LEI, NATUREZA, COBERTURA, TIPO_DESPESA, DECODE(CTPMNCPRE,'G','OG','J','PJ',nvl(CTPMNCPRE,'D')), CTIPOCONT, TO_DATE('01/'||CCOMPLOTE,'DD/MM/YYYY')) DESCRICAO_DESPESA,
                         CCATELOTE, NNUMECONT, NPROTLOTE, CCODITITU, NDIA_VENCI, NATUREZA, COBERTURA, DRECELOTE, CCORTCONT, CNOMEUSUA,CRAZAEMPR,NTITUUSUA,C_CGCEMPR, DATENCONT, DPREVLOTE,
                         TRUNC(DCRIACONT) DCRIACONT,NNUMEUSUA, NNUMEPLAN,
                         MAX((SELECT MAX(CNUMEPPRE) FROM FINPPRE WHERE NNUMEPPRE = TMP_CTB_EC_2009.NNUMEPPRE)) CNUMEPPRE, TRUNC(DATA_LANCAMENTO) DATA_LANCAMENTO, BENEFICIARIO, MODALIDADE, REDE, LEI, TIPO_DESPESA, CTIPOCONT, TO_CHAR(DATENCONT,'MM/YYYY') COMPETENCIA_OCORRIDO, CCOMPLOTE, POOL_DE_RISCO,
                     SUM(HONORARIOS*FATOR_REDE_PROPRIA(NNUMEPRES,CCOMPLOTE)) HONORARIOS
                    FROM TMP_CTB_EC_2009
                   WHERE CCOMPLOTE IN (SELECT REGEXP_SUBSTR(v_competencias,'[^,]+', 1, LEVEL)
                                         FROM DUAL
                                       CONNECT BY REGEXP_SUBSTR(v_competencias, '[^,]+', 1, LEVEL) IS NOT NULL)
                     AND (((CTIPOCONT = ('A') AND (NNUMEGLOSA IS NULL OR CGLOSALOTE IN ('2','3','5','7'))) OR (CTIPOCONT <> 'G' AND CTIPOCONT <> 'A')) OR ((CTIPOCONT = ('G') AND (NNUMEGLOSA IS NULL OR CGLOSALOTE IN ('2','3','5','7'))) AND v_FormaContabRecurso = 'D')) AND CCTB_CONGE = 'S' AND NVL(CPROVLOTE,'S') = 'S'
                     AND CDESPCONT NOT IN ('9','5','O','T','F')
                     AND HONORARIOS <> 0
                   GROUP BY CNOMEPRES,CPESSPRES, NNUMEPRES, CCGC_PRES,
                            DECODE(CGPAGLOTE,'R',INTEGRA_CTB_PLANO.RETORNA_PLANO_REEMBOLSO('01/' || CCOMPLOTE),
                                                 INTEGRA_CTB.RETORNA_PLANO_PRESTADOR(NNUMEPRES,NNUMECPPRE,'01/' || CCOMPLOTE,TIPO_CONTAPRESTADOR)),
                            INTEGRA_CTB_PLANO.RETORNA_CODIGO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO), MODALIDADE, REDE, LEI, NATUREZA, COBERTURA, TIPO_DESPESA, DECODE(CTPMNCPRE,'G','OG','J','PJ',nvl(CTPMNCPRE,'D')), CTIPOCONT, TO_DATE('01/'||CCOMPLOTE,'DD/MM/YYYY'),ATO_COOPERATIVO, NNUMECONT),
                            INTEGRA_CTB_PLANO.RETORNA_DESCRICAO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO), MODALIDADE, REDE, LEI, NATUREZA, COBERTURA, TIPO_DESPESA, DECODE(CTPMNCPRE,'G','OG','J','PJ',nvl(CTPMNCPRE,'D')), CTIPOCONT, TO_DATE('01/'||CCOMPLOTE,'DD/MM/YYYY')),
                            CCATELOTE, NNUMECONT, NPROTLOTE, CCODITITU, NDIA_VENCI, NATUREZA, COBERTURA, DRECELOTE, CCORTCONT, CNOMEUSUA,CRAZAEMPR,NTITUUSUA,C_CGCEMPR, DATENCONT, DPREVLOTE,
                            TRUNC(DCRIACONT),NNUMEUSUA, NNUMEPLAN,BENEFICIARIO, MODALIDADE, REDE, LEI, TIPO_DESPESA, CTIPOCONT, TRUNC(DATA_LANCAMENTO), CCOMPLOTE, POOL_DE_RISCO
                  ORDER BY 6,7) loop

        v_dados.CNOMEPRES           :=   reg.CNOMEPRES;
        v_dados.NNUMEPRES           :=   reg.NNUMEPRES;
        v_dados.PLANO_PRESTADOR     :=   reg.PLANO_PRESTADOR;
        v_dados.CODIGO_DESPESA      :=   reg.CODIGO_DESPESA;
        v_dados.CCATELOTE           :=   reg.CCATELOTE;
        v_dados.NNUMECONT           :=   reg.NNUMECONT;
        v_dados.NPROTLOTE           :=   reg.NPROTLOTE;
        v_dados.CCODITITU           :=   reg.CCODITITU;
        v_dados.NATUREZA            :=   reg.NATUREZA;
        v_dados.COBERTURA           :=   reg.COBERTURA;
        v_dados.DRECELOTE           :=   reg.DRECELOTE;
        v_dados.CCORTCONT           :=   reg.CCORTCONT;
        v_dados.CRAZAEMPR           :=   reg.CRAZAEMPR;
        v_dados.C_CGCEMPR           :=   reg.C_CGCEMPR;
        v_dados.DATENCONT           :=   reg.DATENCONT;
        v_dados.DPREVLOTE           :=   reg.DPREVLOTE;
        v_dados.NNUMEUSUA           :=   reg.NNUMEUSUA;
        v_dados.CNUMEPPRE           :=   reg.CNUMEPPRE;
        v_dados.DATA_LANCAMENTO     :=   reg.DATA_LANCAMENTO;
        v_dados.BENEFICIARIO        :=   reg.BENEFICIARIO;
        v_dados.MODALIDADE          :=   reg.MODALIDADE;
        v_dados.REDE                :=   reg.REDE;
        v_dados.LEI                 :=   reg.LEI;
        v_dados.TIPO_DESPESA        :=   reg.TIPO_DESPESA;
        v_dados.HONORARIOS          :=   reg.HONORARIOS;
        v_dados.POOL_DE_RISCO       :=   reg.POOL_DE_RISCO;

        pipe row (v_dados);
      end loop;
    elsif p_Quadro = '1' then
      select hssconf.cce__conf into v_cce__conf from hssconf;

      for comp in (SELECT REGEXP_SUBSTR(v_competencias,'[^,]+', 1, LEVEL) COMPETENCIA
                     FROM DUAL
                   CONNECT BY REGEXP_SUBSTR(v_competencias, '[^,]+', 1, LEVEL) IS NOT NULL) loop
        for reg in (SELECT FINPRES.CNOMEPRES, EG.NNUMECONT, NPROTLOTE, EG.NNUMECONGE, DRECELOTE, CCORTCONT, DATENCONT, DPREVLOTE, CTPAGLOTE, FINPRES.NNUMEPRES, EG.NNUMEUSUA,
                           INTEGRA_CTB_PLANO.RETORNA_CODIGO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO), MODALIDADE, DECODE(CGPAGLOTE,'R','R',REDE), LEI, NATUREZA, COBERTURA, TIPO_DESPESA,DECODE(ID_PACOTE,NULL,'G','GP'), CTIPOCONT, TO_DATE('01/'||CCOMPLOTE,'DD/MM/YYYY'), ATO_COOPERATIVO, EG.NNUMECONT) CODIGO,
                           INTEGRA_CTB_PLANO.RETORNA_DESCRICAO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO), MODALIDADE, DECODE(CGPAGLOTE,'R','R',REDE), LEI, NATUREZA, COBERTURA, TIPO_DESPESA, DECODE(ID_PACOTE,NULL,'G','GP'), CTIPOCONT) DESCRICAO,
                           INTEGRA_CTB_PLANO.RETORNA_CODIGO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO), MODALIDADE, DECODE(CGPAGLOTE,'R','R',REDE), LEI, NATUREZA, COBERTURA, TIPO_DESPESA, DECODE(CTPMNCPRE,'G','OG','J','PJ',nvl(CTPMNCPRE,'D')), CTIPOCONT, TO_DATE('01/'||CCOMPLOTE,'DD/MM/YYYY'), ATO_COOPERATIVO, EG.NNUMECONT) CODIGO_DESPESA,
                           INTEGRA_CTB_PLANO.RETORNA_DESCRICAO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO), MODALIDADE, DECODE(CGPAGLOTE,'R','R',REDE), LEI, NATUREZA, COBERTURA, TIPO_DESPESA, DECODE(CTPMNCPRE,'G','OG','J','PJ',nvl(CTPMNCPRE,'D')), CTIPOCONT, TO_DATE('01/'||CCOMPLOTE,'DD/MM/YYYY')) DESCRICAO_DESPESA,
                           DECODE(CGPAGLOTE,'R','R',REDE) REDE, CTIPOPMED, MODALIDADE, LEI, NATUREZA, COBERTURA, NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO) BENEFICIARIO, TIPO_DESPESA,
                           CCODITITU,CNOMEUSUA,CRAZAEMPR,NTITUUSUA,C_CGCEMPR,DECODE(NVL(CANS_PLAN,'S'),'N','N',DECODE(NVL(CANS_TITU,'S'),'N','N',NVL(CANS_USUA,'S'))) ANS, TRUNC(DCRIACONT) DCRIACONT, NDIA_VENCI, TRUNC(DATA_LANCAMENTO) DATA_LANCAMENTO, TO_CHAR(DATENCONT, 'MM/YYYY') COMPETENCIA_OCORRIDO,POOL_DE_RISCO,
                           (HONORARIOS * FATOR_REDE_PROPRIA(EG.NNUMEPRES,CCOMPLOTE)) HONORARIOS
                      FROM TMP_CTB_EC_GLOSADO_2009 EG, FINPRES
                     WHERE CCOMPLOTE = comp.COMPETENCIA
                       AND CDESPCONT NOT IN ('9','5','O','T','F')
                       AND EG.NNUMEPRES = FINPRES.NNUMEPRES(+) AND CGLOSALOTE NOT IN ('2','3','5') AND CTIPOCONT <> 'G' AND CTIPOCONT <> 'A'
                       AND ((CGLOSALOTE <> '4') OR (CGLOSALOTE = '4' AND (EG.NNUMECONT IN(SELECT FINCPRE.NNUMECONT FROM FINCPRE,FINEVEN WHERE FINCPRE.NNUMECONT = EG.NNUMECONT AND FINCPRE.NNUMEEVEN = FINEVEN.NNUMEEVEN AND FINCPRE.NNUMEGLOSA IS NOT NULL AND CDC__EVEN = 'D' UNION ALL SELECT ORIGEM.NNUMECONT FROM FINCPRE ORIGEM, FINADPRE WHERE ORIGEM.NNUMECPRE = FINADPRE.NORIGCPRE AND ORIGEM.NNUMECONT = EG.NNUMECONT) OR CGPAGLOTE = 'R')))
                       AND FATOR_REDE_PROPRIA(EG.NNUMEPRES,CCOMPLOTE) = 1
                     UNION ALL
                    SELECT FINPRES.CNOMEPRES, EG.NNUMECONT, NPROTLOTE, EG.NNUMECONGE, DRECELOTE, CCORTCONT, DATENCONT, DPREVLOTE, CTPAGLOTE, FINPRES.NNUMEPRES, EG.NNUMEUSUA,
                           INTEGRA_CTB_PLANO.RETORNA_CODIGO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO), MODALIDADE, DECODE(CGPAGLOTE,'R','R',REDE), LEI, NATUREZA, COBERTURA, TIPO_DESPESA,DECODE(ID_PACOTE,NULL,'G','GP'), CTIPOCONT, TO_DATE('01/'||CCOMPLOTE,'DD/MM/YYYY'), ATO_COOPERATIVO, EG.NNUMECONT) CODIGO,
                           INTEGRA_CTB_PLANO.RETORNA_DESCRICAO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO), MODALIDADE, DECODE(CGPAGLOTE,'R','R',REDE), LEI, NATUREZA, COBERTURA, TIPO_DESPESA, DECODE(ID_PACOTE,NULL,'G','GP'), CTIPOCONT) DESCRICAO,
                           INTEGRA_CTB_PLANO.RETORNA_CODIGO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO), MODALIDADE, DECODE(CGPAGLOTE,'R','R',REDE), LEI, NATUREZA, COBERTURA, TIPO_DESPESA, DECODE(FINCPRE.CTPMNCPRE,'G','OG','J','PJ',nvl(FINCPRE.CTPMNCPRE,'D')), CTIPOCONT, TO_DATE('01/'||CCOMPLOTE,'DD/MM/YYYY'), ATO_COOPERATIVO, EG.NNUMECONT) CODIGO_DESPESA,
                           INTEGRA_CTB_PLANO.RETORNA_DESCRICAO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO), MODALIDADE, DECODE(CGPAGLOTE,'R','R',REDE), LEI, NATUREZA, COBERTURA, TIPO_DESPESA, DECODE(FINCPRE.CTPMNCPRE,'G','OG','J','PJ',nvl(FINCPRE.CTPMNCPRE,'D')), CTIPOCONT, TO_DATE('01/'||CCOMPLOTE,'DD/MM/YYYY')) DESCRICAO_DESPESA,
                           DECODE(CGPAGLOTE,'R','R',REDE), CTIPOPMED, SUBSTR(MODALIDADE,1,4) MODALIDADE, SUBSTR(LEI,1,1) LEI, SUBSTR(NATUREZA,1,1) NATUREZA, SUBSTR(COBERTURA,1,2) COBERTURA, NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO) BENEFICIARIO, TIPO_DESPESA,
                           CCODITITU,CNOMEUSUA,CRAZAEMPR,NTITUUSUA,C_CGCEMPR,DECODE(NVL(CANS_PLAN,'S'),'N','N',DECODE(NVL(CANS_TITU,'S'),'N','N',NVL(CANS_USUA,'S'))) ANS, TRUNC(DCRIACONT) DCRIACONT, NDIA_VENCI, (SELECT DCOMPLOTE FROM HSSLOTE WHERE HSSLOTE.NNUMELOTE = FINCPRE.NGLOSLOTE) DATA_LANCAMENTO, TO_CHAR(DATENCONT, 'MM/YYYY') COMPETENCIA_OCORRIDO, FUN_CONTRATO_POOL_DE_RISCO(EG.NNUMETITU,DATA_LANCAMENTO) POOL_DE_RISCO,
                           (HONORARIOS * FATOR_REDE_PROPRIA(EG.NNUMEPRES,CCOMPLOTE)) HONORARIOS
                      FROM CTB_EC_GLOSADO_2009 EG, FINCPRE, FINPRES
                     WHERE FINCPRE.NGLOSLOTE IN (SELECT HSSLOTE.NNUMELOTE FROM HSSLOTE WHERE HSSLOTE.NNUMELOTE = FINCPRE.NGLOSLOTE AND HSSLOTE.CCOMPLOTE = comp.COMPETENCIA)
                       and fincpre.nnumelote <> ngloslote
                       and fincpre.nnumelote = EG.nnumelote
                       and fincpre.nnumecont = EG.nnumecont
                       and fincpre.nnumeglosa = EG.nnumeglosa
                       and cctb_conge = 'S' AND NVL(CPROVLOTE,'S') = 'S'
                       AND CDESPCONT NOT IN ('9','5','O','T','F')
                       AND EG.NNUMEPRES = FINPRES.NNUMEPRES(+) AND CTIPOCONT <> 'G' AND CTIPOCONT <> 'A'
                       AND FATOR_REDE_PROPRIA(EG.NNUMEPRES,CCOMPLOTE) = 1
                     UNION ALL
                    SELECT FINPRES.CNOMEPRES, EG.NNUMECONT, NPROTLOTE, EG.NNUMECONGE, DRECELOTE, CCORTCONT, DATENCONT, DPREVLOTE, CTPAGLOTE, FINPRES.NNUMEPRES, EG.NNUMEUSUA,
                           INTEGRA_CTB_PLANO.RETORNA_CODIGO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO), MODALIDADE, DECODE(CGPAGLOTE,'R','R',REDE), LEI, NATUREZA, COBERTURA, TIPO_DESPESA,DECODE(NNUMEPACOT,NULL,'G','GP'), CTIPOCONT, TO_DATE('01/'||CCOMPLOTE,'DD/MM/YYYY'), ATO_COOPERATIVO, EG.NNUMECONT) CODIGO,
                           INTEGRA_CTB_PLANO.RETORNA_DESCRICAO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO), MODALIDADE, DECODE(CGPAGLOTE,'R','R',REDE), LEI, NATUREZA, COBERTURA, TIPO_DESPESA, DECODE(NNUMEPACOT,NULL,'G','GP'), CTIPOCONT) DESCRICAO,
                           INTEGRA_CTB_PLANO.RETORNA_CODIGO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO), MODALIDADE, DECODE(CGPAGLOTE,'R','R',REDE), LEI, NATUREZA, COBERTURA, TIPO_DESPESA, DECODE(CTPMNCPRE,'G','OG','J','PJ',nvl(CTPMNCPRE,'D')), CTIPOCONT, TO_DATE('01/'||CCOMPLOTE,'DD/MM/YYYY'), ATO_COOPERATIVO, EG.NNUMECONT) CODIGO_DESPESA,
                           INTEGRA_CTB_PLANO.RETORNA_DESCRICAO_DESPESA(NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO), MODALIDADE, DECODE(CGPAGLOTE,'R','R',REDE), LEI, NATUREZA, COBERTURA, TIPO_DESPESA, DECODE(CTPMNCPRE,'G','OG','J','PJ',nvl(CTPMNCPRE,'D')), CTIPOCONT, TO_DATE('01/'||CCOMPLOTE,'DD/MM/YYYY')) DESCRICAO_DESPESA,
                           DECODE(CGPAGLOTE,'R','R',REDE), CTIPOPMED, MODALIDADE, LEI, NATUREZA, COBERTURA, NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),BENEFICIARIO) BENEFICIARIO, TIPO_DESPESA,
                           CCODITITU,CNOMEUSUA,CRAZAEMPR,NTITUUSUA,C_CGCEMPR,DECODE(NVL(CANS_PLAN,'S'),'N','N',DECODE(NVL(CANS_TITU,'S'),'N','N',NVL(CANS_USUA,'S'))) ANS, TRUNC(DCRIACONT) DCRIACONT, NDIA_VENCI, TRUNC(DATA_LANCAMENTO) DATA_LANCAMENTO, TO_CHAR(DATENCONT, 'MM/YYYY') COMPETENCIA_OCORRIDO, POOL_DE_RISCO,
                           ((HONORARIOS * (-1)) * FATOR_REDE_PROPRIA(EG.NNUMEPRES,CCOMPLOTE)) HONORARIOS
                      FROM TMP_CTB_EC_2009 EG, FINPRES
                     WHERE CCOMPLOTE = comp.COMPETENCIA
                       AND CDESPCONT NOT IN ('9','5','O','T','F')
                       AND EG.NNUMEPRES = FINPRES.NNUMEPRES(+)
                       AND CTIPOCONT IN ('G')
                       AND (NNUMEGLOSA IS NULL OR CGLOSALOTE IN ('2','3','5','7'))
                       AND v_FormaContabRecurso = 'G'
                       AND FATOR_REDE_PROPRIA(EG.NNUMEPRES,CCOMPLOTE) = 1
                     UNION ALL
                    SELECT FINPRES.CNOMEPRES, EG.ID_CONTA, NPROTLOTE, EG.NNUMECONGE, DRECELOTE, CCORTCONT, DATENCONT, DPREVLOTE, CTPAGLOTE, FINPRES.NNUMEPRES, EG.ID_USUARIO,
                           RETORNA_CODIGO_CONTABIL(INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CBENETITU,CLEI_PLAN,CMODAPLAN,CNATUTITU,CCOBEPLAN,REDE,TIPO_DESPESA,EG.NNUMETITU,NNUMEPAGA,2,SEQUENCIA, ID,TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,SYSDATE,FORMA_PAGAMENTO,ID_CONTA)) CODIGO,
                           'RESTITUICAO DE GLOSA ACORDADA NO AJIUS' DESCRICAO,
                           RETORNA_CODIGO_CONTABIL(INTEGRA_CTB_PLANO.CONTA_CONTABIL_MENSALIDADE(CBENETITU,CLEI_PLAN,CMODAPLAN,CNATUTITU,CCOBEPLAN,REDE,TIPO_DESPESA,EG.NNUMETITU,NNUMEPAGA,1,SEQUENCIA, ID,TIPO_PESSOA,VALOR,DESPESA,DPAGAPAGA,DCREDPAGA,SYSDATE,FORMA_PAGAMENTO,ID_CONTA)) CODIGO_DESPESA,
                           'RESTITUICAO DE GLOSA ACORDADA NO AJIUS' DESCRICAO_DESPESA,
                           substr(REDE,1,1), '' CTIPOPMED, CMODAPLAN MODALIDADE, CLEI_PLAN LEI, CNATUTITU NATUREZA, CCOBEPLAN COBERTURA, NVL(DECODE(CDESPCONT,'5',CDESPCONT,'9',CDESPCONT,'F','5','O','5','T','5',NULL),CBENETITU) BENEFICIARIO, SUBSTR(TIPO_DESPESA,1,1),
                           substr(RETORNA_CODIGO_CONTRATO(EG.NNUMETITU),1,20) CCODITITU, substr(RETORNA_NOME_USUARIO(HSSCONT.NNUMEUSUA),1,50) CNOMEUSUA,FINPRES.CNOMEPRES CRAZAEMPR,ID_TITULAR NTITUUSUA,FINPRES.CCGC_PRES C_CGCEMPR,DECODE(NVL(CANS_PLAN,'S'),'N','N',NVL(CANS_TITU,'S')) ANS, TRUNC(DCRIACONT) DCRIACONT, to_number(substr(DVENCPAGA,1,2)) NDIA_VENCI, TRUNC(COMPETENCIA_BASE_RN314) DATA_LANCAMENTO, TO_CHAR(DATENCONT, 'MM/YYYY') COMPETENCIA_OCORRIDO, POOL_DE_RISCO,
                           VALOR HONORARIOS
                      FROM TABLE (PKG_REG_AUXILIARES.FUN_COMP_ACRES_DESC('01/'||comp.COMPETENCIA,LAST_DAY('01/'||comp.COMPETENCIA), v_cce__conf, null, null, '6')) EG,HSSCONT,HSSLOTE,FINPRES
                     WHERE to_char(COMPETENCIA_BASE_RN314,'MM/YYYY') = comp.COMPETENCIA
                       AND EG.SEQUENCIA = 15 --Só serão listados Acres/Desc Referentes ao Ajius cobrados em mensalidades
                       AND EG.ID_CONTA = HSSCONT.NNUMECONT
                       AND HSSCONT.NNUMELOTE = HSSLOTE.NNUMELOTE
                       AND HSSCONT.NNUMEPRES = FINPRES.NNUMEPRES
                    ORDER BY 14,15) loop

          if reg.REDE = 'R' then
            v_dados.PLANO_PRESTADOR     :=   INTEGRA_CTB_PLANO.RETORNA_PLANO_REEMBOLSO('01/' || comp.COMPETENCIA);
          else
            v_dados.PLANO_PRESTADOR     :=   INTEGRA_CTB.RETORNA_PLANO_PRESTADOR(reg.NNUMEPRES,null,'01/' || comp.COMPETENCIA,1);
          end if;
          v_dados.CNOMEPRES           :=   reg.CNOMEPRES;
          v_dados.NNUMEPRES           :=   reg.NNUMEPRES;
          v_dados.CODIGO_DESPESA      :=   reg.CODIGO;
          v_dados.NNUMECONT           :=   reg.NNUMECONT;
          v_dados.NPROTLOTE           :=   reg.NPROTLOTE;
          v_dados.CCODITITU           :=   reg.CCODITITU;
          v_dados.NATUREZA            :=   reg.NATUREZA;
          v_dados.COBERTURA           :=   reg.COBERTURA;
          v_dados.DRECELOTE           :=   reg.DRECELOTE;
          v_dados.CCORTCONT           :=   reg.CCORTCONT;
          v_dados.DATENCONT           :=   reg.DATENCONT;
          v_dados.DPREVLOTE           :=   reg.DPREVLOTE;
          v_dados.NNUMEUSUA           :=   reg.NNUMEUSUA;
          v_dados.BENEFICIARIO        :=   reg.BENEFICIARIO;
          v_dados.MODALIDADE          :=   reg.MODALIDADE;
          v_dados.REDE                :=   reg.REDE;
          v_dados.LEI                 :=   reg.LEI;
          v_dados.TIPO_DESPESA        :=   reg.TIPO_DESPESA;
          v_dados.HONORARIOS          :=   reg.HONORARIOS;
          v_dados.POOL_DE_RISCO       :=   reg.POOL_DE_RISCO;
          pipe row (v_dados);
        end loop;
      end loop;
    end if;
  end fun_retorna_ctb_ec_2009;

  function fun_ProcessaCsv_ec2009 (p_regInicio    in number  ,
                                   p_regFinal     in number  ,
                                   p_competencias in varchar2,
                                   p_quadro       in varchar2) return clob as

    v_livro       clob;
    v_tamanho     number;
    v_tipo_cober  varchar(20);

    cursor cr_impressaotmp is
      select *
        from (select rownum r_id, tab.*
                from (select *
                        from table(pkg_reg_auxiliares.fun_retorna_ctb_ec_2009(p_competencias,p_quadro))
                       order by codigo_despesa) tab
               where rownum <= nvl(p_regfinal,v_tamanho)) tab
       where r_id >= nvl(p_reginicio,1);

    cursor cr_totalReg is
      select count(*)
        from table(pkg_reg_auxiliares.fun_retorna_ctb_ec_2009(p_competencias,p_quadro));

    cursor cr_dados_prestador(p_prestador in number) is
      select pkg_prestador.retorna_classificacaoprest(id_prestador) cdescclapr, nvl(cpf,cnpj) cgc_pres
        from table (pkg_prestador.dados_prestador(p_prestador));

    cursor cr_dados_beneficiario(p_beneficiario in number) is
      select parentesco_extenso, codigo, nome, id_contrato, retorna_registro_plano(id_plano) registro_plano
        from table (pkg_beneficiario.dados_beneficiario(p_beneficiario));

    cursor cr_dados_titular(p_beneficiario in number) is
      select nome, cpf
        from table (pkg_beneficiario.dados_titular_beneficiario(p_beneficiario));

    cursor cr_dados_contrato(p_contrato in number) is
      select congenere
        from table (pkg_contrato.dados_contrato(p_contrato));

    v_dados_pres  cr_dados_prestador%rowtype;
    v_dados_benef cr_dados_beneficiario%rowtype;
    v_dados_titu  cr_dados_titular%rowtype;
    v_dados_cont  cr_dados_contrato%rowtype;

  begin
    open  cr_totalReg;
    fetch cr_totalReg into v_tamanho;
    close cr_totalReg;

    v_livro  := ' ';   -- clob precisa ser iniciado para uso do "append";

    for reg in cr_impressaoTmp loop
      open  cr_dados_prestador(reg.NNUMEPRES);
      fetch cr_dados_prestador into v_dados_pres;
      close cr_dados_prestador;

      open  cr_dados_beneficiario(reg.NNUMEUSUA);
      fetch cr_dados_beneficiario into v_dados_benef;
      close cr_dados_beneficiario;

      open  cr_dados_titular(reg.NNUMEUSUA);
      fetch cr_dados_titular into v_dados_titu;
      close cr_dados_titular;

      open  cr_dados_contrato(v_dados_benef.id_contrato);
      fetch cr_dados_contrato into v_dados_cont;
      close cr_dados_contrato;

      if p_quadro = '0' then
        if reg.COBERTURA = '04' then
          v_tipo_cober := 'ODONTO';
        else
          v_tipo_cober := 'MEDICO-HOSPITALAR';
        end if;

        dbms_lob.append(v_livro,retorna_codigo_contabil(reg.PLANO_PRESTADOR)             || ';' ||    -- Código Passivo
                                v_dados_pres.cdescclapr                                  || ';' ||    -- Classificação Prestador
                                reg.CODIGO_DESPESA                                       || ';' ||    -- Código Despesa
                                INTEGRA_CTB_PLANO.RETORNA_MODALIDADE(reg.MODALIDADE)     || ';' ||    -- Modalidade
                                INTEGRA_CTB_PLANO.RETORNA_BENEFICIARIO(reg.BENEFICIARIO) || ';' ||    -- Beneficiário
                                INTEGRA_CTB_PLANO.RETORNA_LEI(reg.LEI)                   || ';' ||    -- Lei
                                INTEGRA_CTB_PLANO.RETORNA_NATUREZA(reg.NATUREZA)         || ';' ||    -- Natureza
                                INTEGRA_CTB_PLANO.RETORNA_COBERTURA(reg.COBERTURA)       || ';' ||    -- Cobertura
                                v_tipo_cober                                             || ';' ||    -- Tipo cobertura
                                INTEGRA_CTB_PLANO.RETORNA_TIPO_DESPESA(reg.TIPO_DESPESA) || ';' ||    -- Tipo despesa
                                INTEGRA_CTB_PLANO.RETORNA_REDE(reg.REDE)                 || ';' ||    -- Rede
                                reg.CNOMEPRES                                            || ';' ||    -- Prestador
                                v_dados_pres.cgc_pres                                    || ';' ||    -- CPF/CNPJ prestador
                                '5-Recibo prestador'                                     || ';' ||    -- Tipo de documento
                                reg.CNUMEPPRE                                            || ';' ||    -- Número do documento
                                reg.DRECELOTE                                            || ';' ||    -- Data do conhecimento do evento
                                reg.DATA_LANCAMENTO                                      || ';' ||    -- Data de contabilização do evento
                                v_dados_benef.codigo                                     || ';' ||    -- Cód Usuário
                                nvl(v_dados_benef.nome,reg.CCORTCONT)                    || ';' ||    -- Usuario
                                v_dados_benef.parentesco_extenso                         || ';' ||    -- Grau parentesco
                                reg.NNUMECONT                                            || ';' ||    -- Conta Médica
                                reg.NPROTLOTE                                            || ';' ||    -- Lote
                                reg.DATENCONT                                            || ';' ||    -- Atendimento
                                reg.DPREVLOTE                                            || ';' ||    -- Vencimento
                                v_dados_titu.cpf                                         || ';' ||    -- Cpf/CGC do Titular
                                v_dados_titu.nome                                        || ';' ||    -- Titular
                                nvl(reg.C_CGCEMPR,v_dados_titu.cpf)                      || ';' ||    -- CPF/CGC responsável
                                nvl(reg.CRAZAEMPR,v_dados_titu.nome)                     || ';' ||    -- Responsável contrato
                                reg.CCODITITU                                            || ';' ||    -- Contrato
                                v_dados_benef.registro_plano                             || ';' ||    -- Registro plano/RPS/SCPA
                                v_dados_cont.congenere                                   || ';' ||    -- Congenere
                                reg.HONORARIOS                                           || ';' ||    -- Valor
                                reg.CCATELOTE                                            || ';' ||    -- Competência de atendimento
                                reg.POOL_DE_RISCO                                        || chr(13)); -- Pool de risco

      elsif p_quadro = '1' then
        dbms_lob.append(v_livro,retorna_codigo_contabil(reg.PLANO_PRESTADOR)             || ';' ||    -- Código Passivo
                                v_dados_pres.cdescclapr                                  || ';' ||    -- Classificação Prestador
                                reg.CODIGO_DESPESA                                       || ';' ||    -- Código Despesa
                                INTEGRA_CTB_PLANO.RETORNA_MODALIDADE(reg.MODALIDADE)     || ';' ||    -- Modalidade
                                INTEGRA_CTB_PLANO.RETORNA_BENEFICIARIO(reg.BENEFICIARIO) || ';' ||    -- Beneficiário
                                INTEGRA_CTB_PLANO.RETORNA_LEI(reg.LEI)                   || ';' ||    -- Lei
                                INTEGRA_CTB_PLANO.RETORNA_NATUREZA(reg.NATUREZA)         || ';' ||    -- Natureza
                                INTEGRA_CTB_PLANO.RETORNA_COBERTURA(reg.COBERTURA)       || ';' ||    -- Cobertura
                                INTEGRA_CTB_PLANO.RETORNA_TIPO_DESPESA(reg.TIPO_DESPESA) || ';' ||    -- Tipo despesa
                                INTEGRA_CTB_PLANO.RETORNA_REDE(reg.REDE)                 || ';' ||    -- Rede
                                TO_CHAR(reg.DATENCONT, 'MM/YYYY')                        || ';' ||    -- Comp. Ocor..
                                reg.CNOMEPRES                                            || ';' ||    -- Prestador
                                reg.NNUMECONT                                            || ';' ||    -- Conta Médica
                                reg.CCODITITU                                            || ';' ||    -- Contrato
                                reg.DRECELOTE                                            || ';' ||    -- Dt de entrega
                                v_dados_benef.codigo                                     || ';' ||    -- Cód Usuário
                                nvl(v_dados_benef.nome,reg.CCORTCONT)                    || ';' ||    -- Usuario
                                reg.NPROTLOTE                                            || ';' ||    -- Lote
                                reg.DATENCONT                                            || ';' ||    -- Atendimento
                                reg.DPREVLOTE                                            || ';' ||    -- Vencimento
                                v_dados_titu.cpf                                         || ';' ||    -- Cpf/CGC do Titular
                                v_dados_titu.nome                                        || ';' ||    -- Titular
                                reg.HONORARIOS                                           || ';' ||    -- Valor
                                v_dados_cont.congenere                                   || ';' ||    -- Congenere
                                reg.POOL_DE_RISCO                                        || chr(13)); -- Pool de risco
      end if;
    end loop;
    return trim(v_livro);

  end fun_ProcessaCsv_ec2009;
--Fim do processamento de contas médicas
begin
  if (pkg_util.valida_data(parametro_string('VIGENCIA_CONTAB_EVCO')) = 'S') then
    vVigenciaContabEvcon := to_date(parametro_string('VIGENCIA_CONTAB_EVCO'),'DD/MM/YYYY');
  else
    vVigenciaContabEvcon := trunc(sysdate) + 1;
  end if;
end PKG_REG_AUXILIARES;