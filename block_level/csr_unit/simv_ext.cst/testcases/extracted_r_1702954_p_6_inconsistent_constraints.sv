class c_1702954_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702954_6;
    c_1702954_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11z0000z0100010x10zz1x1010xz1z01xzzzzzzxxxxzzzzxzzzxzxzxxxxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
