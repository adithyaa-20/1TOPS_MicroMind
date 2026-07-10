class c_1702021_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702021_6;
    c_1702021_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzxzz01xz001zzz0zz100xz1z01x01zzzxxzzzxzxzzzzzxzxzxxxzxxzzxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
