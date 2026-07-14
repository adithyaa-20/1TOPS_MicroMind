class c_362_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_362_5;
    c_362_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xz0x01x1xx00110x0011111xz1zzz00zxxxzxxxzzxzxzzxzxzzzxxzxxxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
