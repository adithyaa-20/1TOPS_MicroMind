class c_1702776_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702776_6;
    c_1702776_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01000zz1z1z0110zzz0xzx100xzz1x0xzzxzxxxxzxxzxzzxzzxzzzxxxzxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
