class c_1705145_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705145_6;
    c_1705145_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xx01x00z0x1z0xz0000zzxx1xx1x00xxxzzxzzxxxxxxxzxxxzxzxzzzzzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
