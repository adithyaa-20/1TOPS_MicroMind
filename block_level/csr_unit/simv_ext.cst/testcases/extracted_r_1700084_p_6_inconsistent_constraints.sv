class c_1700084_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700084_6;
    c_1700084_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11xx0zx0z0xx1zxzz1x0zzz101z0z1xxzzzxxzxzzxzzxzzxzxxzzxzxzxxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
