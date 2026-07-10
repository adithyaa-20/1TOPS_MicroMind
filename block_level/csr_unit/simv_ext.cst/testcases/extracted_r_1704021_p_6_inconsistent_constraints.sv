class c_1704021_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704021_6;
    c_1704021_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "111x01xx0x010x1zz1zzz1z1z00x1x0zzxxzzzzzxxxzzxxxzxzzzxxzxzxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
