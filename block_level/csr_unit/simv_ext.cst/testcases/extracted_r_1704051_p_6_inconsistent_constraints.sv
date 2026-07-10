class c_1704051_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704051_6;
    c_1704051_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzz1z1z0001xzz110zzz1x0z1001zz11xxzzxzzzzzxxzxxxxzxzzxzxxxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
