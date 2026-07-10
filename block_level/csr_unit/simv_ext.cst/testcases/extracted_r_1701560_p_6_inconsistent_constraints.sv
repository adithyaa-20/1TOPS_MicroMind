class c_1701560_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701560_6;
    c_1701560_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzz001zz1xz0z1001x1xz1z0z010xx01xxzzzxxxzzxxzxzzxxxxxxzzzzzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
