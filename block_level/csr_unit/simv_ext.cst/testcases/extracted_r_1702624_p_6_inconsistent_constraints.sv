class c_1702624_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702624_6;
    c_1702624_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x001111x10zz0z11100z11zz00z1xzxzzxxzzxxxzzxxzzzzxzxzxxxxxzxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
