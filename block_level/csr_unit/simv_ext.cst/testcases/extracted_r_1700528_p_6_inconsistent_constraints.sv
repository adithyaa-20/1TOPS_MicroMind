class c_1700528_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700528_6;
    c_1700528_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x1xz0x01xxzx0010xzx0111x0xzxz1zzzzzzzxzxzxxzzxxxzzzzzxxxxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
