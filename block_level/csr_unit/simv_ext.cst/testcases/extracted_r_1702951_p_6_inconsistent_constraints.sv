class c_1702951_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702951_6;
    c_1702951_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z010z0101zz110x10x1x0000zxx1xxzxzzxzxzxxxzxzzzzxzzxzxzzxxxzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
