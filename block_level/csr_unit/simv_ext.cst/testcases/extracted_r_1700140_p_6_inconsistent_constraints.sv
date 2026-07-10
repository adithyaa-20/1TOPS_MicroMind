class c_1700140_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700140_6;
    c_1700140_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x10z1zz1x11xz0z11z000z10x1z0zxzzxxzxzzxxzxxzxxzzzxxzzxzxxxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
