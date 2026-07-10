class c_1702170_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702170_6;
    c_1702170_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xz100xzxz01xz100xxzxx10zx0z0xzzxxzzxxzzxxxxzxzxzxxxxxxzxzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
