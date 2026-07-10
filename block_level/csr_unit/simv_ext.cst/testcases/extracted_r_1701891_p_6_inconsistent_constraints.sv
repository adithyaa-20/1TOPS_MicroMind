class c_1701891_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701891_6;
    c_1701891_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz0xxxxxzzxx10xx1xx1xz11z1z0xz0zzxxzxxxzzzzxxxzzzzxzzzzxzzzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
