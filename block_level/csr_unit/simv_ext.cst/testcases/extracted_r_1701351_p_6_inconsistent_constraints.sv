class c_1701351_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701351_6;
    c_1701351_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzz1zzxx01zx11x0zzxzxz00xxx1xx1xxzxxzzxxzxxzxxxxzzzxzxxzxzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
