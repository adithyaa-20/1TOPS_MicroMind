class c_1700380_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700380_6;
    c_1700380_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xzzz0z00x1zz1zzzzzzx1z01zx100xxzzxxxzzxzxzzzxxzzxzzzxxxxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
