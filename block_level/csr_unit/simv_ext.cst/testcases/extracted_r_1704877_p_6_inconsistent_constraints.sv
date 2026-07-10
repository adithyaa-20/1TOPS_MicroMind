class c_1704877_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704877_6;
    c_1704877_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zxx10z01x00z1zzzz1x0z10z10zxz1xxxzxxzzzzxzzxxxxzzzxzzxzxxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
