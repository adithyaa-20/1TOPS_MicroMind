class c_1700341_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700341_6;
    c_1700341_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z10zz11zzzx0z11x1xzzx0000zxz0000zxzxxxxzzxzxzzzxzxxxzzzzzxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
