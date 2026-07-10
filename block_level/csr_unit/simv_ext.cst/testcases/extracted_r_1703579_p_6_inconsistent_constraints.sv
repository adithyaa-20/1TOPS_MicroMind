class c_1703579_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703579_6;
    c_1703579_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001xz1100x10z0x10x1xz101z0z10001xzzzzxzzzzzxxzxxzxxzxxxzxzxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
