class c_1700420_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700420_6;
    c_1700420_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z010x0z1xzzxzxz1001x0zz110z1zzzzzxxzzxxzxxxxzxxxzxxxzxzxzzzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
