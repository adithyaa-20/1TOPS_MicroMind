class c_1704837_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704837_6;
    c_1704837_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1x0xzxx1001z1x01x0z10x0zz100z1zzxxzxzxzxzxxzxzzzxzxzzzxzxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
