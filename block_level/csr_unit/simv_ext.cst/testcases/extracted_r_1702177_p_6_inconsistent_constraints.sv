class c_1702177_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702177_6;
    c_1702177_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zxzzx0x0zzx1xx1x11xz1x011x011xxxzzxxxxzxzzzzzzxxxxxxzxzzzxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
