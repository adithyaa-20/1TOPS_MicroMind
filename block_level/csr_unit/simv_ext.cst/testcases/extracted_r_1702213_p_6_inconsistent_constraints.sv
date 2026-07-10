class c_1702213_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702213_6;
    c_1702213_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zxz10zz1x001xxx1x101zxz0011z10zzxxxzxzxxzzzzzxxzxzxzxzxzxxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
