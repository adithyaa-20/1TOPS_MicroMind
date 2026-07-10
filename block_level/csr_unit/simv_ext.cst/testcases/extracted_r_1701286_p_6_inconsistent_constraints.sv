class c_1701286_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701286_6;
    c_1701286_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0z11z011zz0010zxxx1011z11xz010xzxxzzzxzxxzzxzxxxzzxzzzzxxxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
