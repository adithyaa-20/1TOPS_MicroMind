class c_1704415_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704415_6;
    c_1704415_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzxx10x10z11zzx11xxz00x01x0x00zxxxxzxxzxxxzxxzxxxxxzzxzzzxzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
