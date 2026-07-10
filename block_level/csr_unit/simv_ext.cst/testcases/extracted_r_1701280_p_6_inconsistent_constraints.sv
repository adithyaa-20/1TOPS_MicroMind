class c_1701280_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701280_6;
    c_1701280_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11z10zxx111011x10z000x00zx10z0zxzzxzzzxzxzzzzxxxzxxzxxzxxzzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
