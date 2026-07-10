class c_1703691_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703691_6;
    c_1703691_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzxz0zz001xz1z1001xx111z100z10xxzxzxzzzzzzxzzzxxxxzxzxxzxzxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
