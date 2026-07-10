class c_1705071_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705071_6;
    c_1705071_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx00zx1x0xx1101zxz111xz11z0xz110zzxzzxxzxxzxxzxxxzzzzzxzxzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
