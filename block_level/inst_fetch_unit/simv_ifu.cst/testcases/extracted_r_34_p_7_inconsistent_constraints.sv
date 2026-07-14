class c_34_7;
    bit[0:0] hold_arready_low = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:90)
    {
       (hold_arready_low == 1'h1);
    }
endclass

program p_34_7;
    c_34_7 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0z0xz001x01xx00zzx0zxx0xz1xx1xxzzxxxzxxxzxxxxxxxzxzzxzxxxxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
