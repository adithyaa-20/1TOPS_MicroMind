class c_1700908_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700908_6;
    c_1700908_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz101x100xx1xx11z100x1z011z0zz1zzxxzxzxxzxxzxxxzzzxzxzxzzzzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
