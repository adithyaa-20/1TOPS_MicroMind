class c_1700515_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700515_6;
    c_1700515_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "110z0001zx110x1x010zxzzx0111z0x0zzzzxxxzxzzxxzzzzzzzxxxxzxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
