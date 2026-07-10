class c_1701686_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701686_6;
    c_1701686_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00z111z0z11100z1z1xz0000xx01x0xzxxxzzxxxxzzzzzzzzzzzxxxzxxzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
