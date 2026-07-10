class c_1703044_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703044_6;
    c_1703044_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "101xx1zzzzzxx10x11010z000z0xxzzzxxxzzzzzzxzzzxxxxxzxxxzzzxxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
