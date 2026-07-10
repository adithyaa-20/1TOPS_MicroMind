class c_1702012_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702012_6;
    c_1702012_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10x0z1z0z0z1x1z00zxzz01x000xxzz1zzxzzxzzzzxxzxzzxzzzxxzxxzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
