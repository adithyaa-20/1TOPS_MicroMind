class c_1700399_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700399_6;
    c_1700399_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01x00zxxx11zzz0101111xzxzxzzxxx1xzzxxzzzzzxzzzxzzzxxxxzzxxzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
