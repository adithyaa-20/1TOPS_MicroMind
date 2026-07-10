class c_1704254_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704254_6;
    c_1704254_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z0x1x00z10zxzxzx0zx1xzxz00xzz1xzzxxxxxxxzzxxxzzxzxzzzxxxzzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
