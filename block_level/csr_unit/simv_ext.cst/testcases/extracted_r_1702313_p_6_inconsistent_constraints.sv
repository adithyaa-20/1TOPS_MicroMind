class c_1702313_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702313_6;
    c_1702313_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx1zz1x1x1xx110111xzz01011110zzzzxxzzzzzxzxxzzxxzxxxxxxzxxxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
