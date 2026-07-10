class c_1704266_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704266_6;
    c_1704266_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xz0001zx110101x10z1zxxxz101x11xxzzxxxzzxzzzzzxzxxzzzzzzxxxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
