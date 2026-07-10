class c_1703941_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703941_6;
    c_1703941_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz1xz0z01x0z0xx0zz1zxx0z1xxzz111xxxxxzzzxxzxzzxxxxzzzxxxzzzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
