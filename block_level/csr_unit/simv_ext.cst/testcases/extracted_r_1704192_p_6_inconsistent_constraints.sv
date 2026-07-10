class c_1704192_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704192_6;
    c_1704192_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz010x0010x00xx0110z010zx0zxz011xzxxzxzzxzxzzxxzzxzxxxzxzxzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
