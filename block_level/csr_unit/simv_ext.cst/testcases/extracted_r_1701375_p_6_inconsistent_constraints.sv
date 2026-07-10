class c_1701375_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701375_6;
    c_1701375_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x0x0zz1xz0xx01x100x00zz1xxzzz0xzzxxxxzzxxxzxzzzzxzzzxxxxxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
