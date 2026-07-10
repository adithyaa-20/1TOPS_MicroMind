class c_1701107_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701107_6;
    c_1701107_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "111x0zx11x1z00x0zxx1z1z11x0x0x0xzzxxzzzzxxzxxzzxxxzxzzzxxzxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
