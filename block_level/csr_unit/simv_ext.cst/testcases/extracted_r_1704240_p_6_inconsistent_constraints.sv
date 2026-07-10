class c_1704240_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704240_6;
    c_1704240_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1z0101xx1z11zx00x01zz110zx0zzzzzzxxxxxxzxxxxxxxxxxzzzxzzzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
