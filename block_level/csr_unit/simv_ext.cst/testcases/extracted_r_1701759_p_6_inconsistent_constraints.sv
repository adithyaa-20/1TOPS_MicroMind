class c_1701759_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701759_6;
    c_1701759_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z101xxx01x01101z01zx0x10101zz0z1zzxzxzzxzxzxzxzzzzzzxzxxzzxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
