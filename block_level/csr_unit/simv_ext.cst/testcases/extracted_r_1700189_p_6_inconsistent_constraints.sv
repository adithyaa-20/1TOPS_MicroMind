class c_1700189_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700189_6;
    c_1700189_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zz1x1xx01001xz1z11x110z1000z00xzzxzxxzzzzzxzzzxxzxzxxzxxzxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
