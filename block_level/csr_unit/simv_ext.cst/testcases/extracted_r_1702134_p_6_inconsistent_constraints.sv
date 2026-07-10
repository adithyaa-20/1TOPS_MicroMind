class c_1702134_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702134_6;
    c_1702134_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxx01zz0x1x1xz0110x11zzzx100xx11xxzzxxxzzzzxzzzxzxxzzxzzzzzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
