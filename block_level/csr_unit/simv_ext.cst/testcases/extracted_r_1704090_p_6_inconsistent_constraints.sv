class c_1704090_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704090_6;
    c_1704090_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz0z10zx1zz1z000z1xzxxzxxxx10xxzxxzzxzzxxxzzzzzzzzzxzzzzzzzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
