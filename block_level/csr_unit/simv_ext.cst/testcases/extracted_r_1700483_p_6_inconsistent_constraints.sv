class c_1700483_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700483_6;
    c_1700483_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x1000zxx1z0111xz111z1z11z10x01xzxxxzxzxzzzxzxxzzzxxxzxzxzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
