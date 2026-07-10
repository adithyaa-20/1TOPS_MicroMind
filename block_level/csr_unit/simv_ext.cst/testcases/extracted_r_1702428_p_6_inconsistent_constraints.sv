class c_1702428_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702428_6;
    c_1702428_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0zz0z1xzz0zx111xz0zxz1x1100zzz0xxzzzzxzxxzxxxzzzxzzxzzxzxzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
