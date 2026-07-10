class c_1702876_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702876_6;
    c_1702876_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx0xxz10x0x01zzxxz00x0x0zxx1zz1xxxxxzzxxxzzzxzxxzzzzzzzxxxzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
