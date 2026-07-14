class c_114_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_114_5;
    c_114_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "000x01xx100zxz10x00xxzzxx0z00001zxxzzxxzzxxzzzxzzxxxxzzzzxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
