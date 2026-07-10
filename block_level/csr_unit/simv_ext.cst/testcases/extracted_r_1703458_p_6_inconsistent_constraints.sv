class c_1703458_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703458_6;
    c_1703458_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1x1z00x01x0zxx1z0xxzxz11zz1zxz1zzzzzxxxxzzzxzxxxzxxzxxxxzzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
