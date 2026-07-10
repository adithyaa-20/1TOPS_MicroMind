class c_1701406_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701406_6;
    c_1701406_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzxzzz0110xzxz0z10z1z1100z111xz1zxzxzxzxxzxxxzzzxxxxxzxxzxxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
