class c_1701082_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701082_6;
    c_1701082_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1xx0z101zzzx00z0xxzx0zx0xz0zxx1xxxxxxzxzzxzxzzzzzzxzzxzzzzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
