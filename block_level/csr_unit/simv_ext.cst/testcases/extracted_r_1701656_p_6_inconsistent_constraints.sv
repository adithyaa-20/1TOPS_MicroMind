class c_1701656_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701656_6;
    c_1701656_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1101z1xz1x11xz00x1x1000x100z1x0zxzxxzzxxxzzzxzzxzxzxxzxzxxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
